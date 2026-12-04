import AVFoundation
import Foundation
import OSLog

#if os(iOS)
import UIKit

@MainActor
final class Sopro {

    static let alturaDaTroca = 0.5

    static let folgaDaTroca = 0.05

    static let duracaoMinimaDoSopro = 0.3

    private enum Lado { case cima, baixo }

    private struct CapturaAudio: @unchecked Sendable {
        let motor: AVAudioEngine
        let analisador: AnalisadorSopro
        let fonteID: Int
        let lado: Lado
        let fonteAnterior: (AVAudioSessionPortDescription, AVAudioSessionDataSourceDescription?)
    }

    private enum FalhaSopro: Error {
        case semMicrofone
        case formatoInvalido(taxa: Double, canais: Int)
        case audio(String)
    }

    private let filaDeAudio = DispatchQueue(label: "AdaLovelace.Sopro.audio", qos: .userInitiated)

    private let sessaoAudio = AVAudioSession.sharedInstance()
    private let log = Logger(subsystem: Bundle.main.bundleIdentifier ?? "AdaLovelace", category: "Sopro")
    private var motor: AVAudioEngine?
    private var analisador: AnalisadorSopro?
    private var fonteIDAtiva: Int?
    private var ignorarMudancaConfiguracao = false
    private var observador: NSObjectProtocol?
    private var categoriaAnterior: (AVAudioSession.Category, AVAudioSession.Mode, AVAudioSession.CategoryOptions)?
    private var fonteAnterior: (AVAudioSessionPortDescription, AVAudioSessionDataSourceDescription?)?
    private var capturaID: UUID?
    private var preparandoCaptura = false
    private var solicitandoPermissao = false
    private var inicioAgendado: Task<Void, Never>?
    private var aoSoprar: (() -> Void)?
    private var tempoSoprando = 0.0
    private var tempoQuieto = 0.0
    private var lado = Lado.cima

    var alturaDaChama = 1.0 {
        didSet {
            guard UIDevice.current.userInterfaceIdiom == .phone else { return }
            let novo: Lado
            switch lado {
            case .cima:  novo = alturaDaChama < Sopro.alturaDaTroca - Sopro.folgaDaTroca ? .baixo : .cima
            case .baixo: novo = alturaDaChama > Sopro.alturaDaTroca + Sopro.folgaDaTroca ? .cima : .baixo
            }
            guard !Sopro.mesmoLado(novo, lado) else { return }
            lado = novo
            log.info("Chama a \(Int(self.alturaDaChama * 100))% da tela: microfone de \(novo == .cima ? "cima" : "baixo").")
            if capturaID != nil {
                trocarCapsulaAtiva()
            }
        }
    }

    func iniciar(aPartirDe instante: ContinuousClock.Instant? = nil, aoSoprar: @escaping () -> Void) {
        self.aoSoprar = aoSoprar
        guard capturaID == nil, inicioAgendado == nil, !solicitandoPermissao else { return }

        if let instante, instante > ContinuousClock.now {
            inicioAgendado = Task { [weak self] in
                try? await Task.sleep(until: instante, clock: .continuous)
                guard let self, !Task.isCancelled else { return }
                inicioAgendado = nil
                solicitarCaptura()
            }
        } else {
            solicitarCaptura()
        }
    }

    private func solicitarCaptura() {
        guard aoSoprar != nil else { return }

        switch AVAudioApplication.shared.recordPermission {
        case .granted:
            iniciarCaptura()
        case .undetermined:
            solicitandoPermissao = true
            Task { [weak self] in
                let permitiu = await AVAudioApplication.requestRecordPermission()
                guard let self else { return }
                solicitandoPermissao = false
                if permitiu, self.aoSoprar != nil { iniciarCaptura() }
            }
        default:
            break
        }
    }

    func parar() {
        aoSoprar = nil
        inicioAgendado?.cancel()
        inicioAgendado = nil
        if capturaID != nil { pararCaptura(restaurarSessao: true) }
    }

    private nonisolated static func escolherFonte(_ lado: Lado, em microfone: AVAudioSessionPortDescription) -> (Lado, AVAudioSessionDataSourceDescription)? {
        let ladoAlternativo: Lado
        switch lado {
        case .cima: ladoAlternativo = .baixo
        case .baixo: ladoAlternativo = .cima
        }

        if let preferido = fonte(lado, em: microfone) {
            return (lado, preferido)
        } else if let alternativo = fonte(ladoAlternativo, em: microfone) {
            return (ladoAlternativo, alternativo)
        }
        return nil
    }

    private nonisolated static func mesmoLado(_ a: Lado, _ b: Lado) -> Bool {
        switch (a, b) {
        case (.cima, .cima), (.baixo, .baixo): return true
        default: return false
        }
    }

    private nonisolated static func limiteDB(para lado: Lado) -> Double {
        switch lado {
        case .cima: return -30.0
        case .baixo: return -36.0
        }
    }

    private func trocarCapsulaAtiva() {
        guard !preparandoCaptura else { return }
        guard let microfone = sessaoAudio.availableInputs?.first(where: { $0.portType == .builtInMic }),
              let (ladoEscolhido, escolhido) = Self.escolherFonte(lado, em: microfone) else {
            return
        }
        do {
            ignorarMudancaConfiguracao = true
            defer { ignorarMudancaConfiguracao = false }
            if escolhido.supportedPolarPatterns?.contains(.omnidirectional) == true {
                try escolhido.setPreferredPolarPattern(.omnidirectional)
            }
            try microfone.setPreferredDataSource(escolhido)
            fonteIDAtiva = escolhido.dataSourceID.intValue
            analisador?.definirLimiteDB(Sopro.limiteDB(para: ladoEscolhido))
            log.info("Ouvindo o sopro pelo microfone \(escolhido.dataSourceName, privacy: .public).")
        } catch {
            log.warning("Reiniciando captura para concluir troca de cápsula: \(error.localizedDescription)")
            pararCaptura(restaurarSessao: false)
            iniciarCaptura()
        }
    }

    private func iniciarCaptura() {
        let id = UUID()
        capturaID = id
        preparandoCaptura = true
        tempoSoprando = 0
        tempoQuieto = 0
        if categoriaAnterior == nil {
            categoriaAnterior = (sessaoAudio.category, sessaoAudio.mode, sessaoAudio.categoryOptions)
        }

        let ladoPedido = lado
        let log = self.log
        let aoDetectar: @Sendable (Bool, Double) -> Void = { [weak self] detectou, duracao in
            DispatchQueue.main.async {
                guard let self, self.capturaID == id else { return }
                let entradaAtiva = self.sessaoAudio.currentRoute.inputs.first
                let usaMicrofoneEscolhido = entradaAtiva?.portType == .builtInMic
                    && (self.fonteIDAtiva == nil || entradaAtiva?.selectedDataSource?.dataSourceID.intValue == self.fonteIDAtiva)
                self.receber(detectou && usaMicrofoneEscolhido, duracao: duracao)
            }
        }

        filaDeAudio.async { [weak self] in
            let resultado = Sopro.montarCaptura(lado: ladoPedido, log: log, aoDetectar: aoDetectar)
            DispatchQueue.main.async {
                self?.concluirInicio(resultado, id: id)
            }
        }
    }

    private func concluirInicio(_ resultado: Result<CapturaAudio, FalhaSopro>, id: UUID) {
        guard capturaID == id else {
            if case .success(let captura) = resultado {
                let motor = captura.motor
                filaDeAudio.async { Sopro.desmontar(motor) }
            }
            return
        }

        preparandoCaptura = false

        switch resultado {
        case .success(let captura):
            motor = captura.motor
            analisador = captura.analisador
            fonteIDAtiva = captura.fonteID
            if fonteAnterior == nil { fonteAnterior = captura.fonteAnterior }
            observarMudancaDeConfiguracao(id: id)
            if aoSoprar == nil {
                pararCaptura(restaurarSessao: true)
            } else if !Sopro.mesmoLado(captura.lado, lado) {
                trocarCapsulaAtiva()
            }
        case .failure(let falha):
            pararCaptura(restaurarSessao: true)
            switch falha {
            case .semMicrofone:
                log.notice("Nenhum microfone embutido disponível para detectar sopro.")
            case .formatoInvalido(let taxa, let canais):
                log.warning("Formato de áudio inválido na entrada (taxa: \(taxa), canais: \(canais)).")
            case .audio(let mensagem):
                log.error("Falha ao iniciar o microfone: \(mensagem, privacy: .public)")
            }
        }
    }

    private func observarMudancaDeConfiguracao(id: UUID) {
        guard let motor else { return }
        observador = NotificationCenter.default.addObserver(
            forName: .AVAudioEngineConfigurationChange, object: motor, queue: nil
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.capturaID == id, self.aoSoprar != nil, !self.ignorarMudancaConfiguracao else { return }
                self.pararCaptura(restaurarSessao: false)
                self.iniciarCaptura()
            }
        }
    }

    private func pararCaptura(restaurarSessao: Bool = true) {
        capturaID = nil
        preparandoCaptura = false
        fonteIDAtiva = nil
        analisador = nil
        if let observador {
            NotificationCenter.default.removeObserver(observador)
            self.observador = nil
        }

        let motor = self.motor
        self.motor = nil
        let fonteAnterior = self.fonteAnterior
        let categoriaAnterior = self.categoriaAnterior
        let sessaoAudio = self.sessaoAudio

        filaDeAudio.async {
            if let motor { Sopro.desmontar(motor) }
            guard restaurarSessao else { return }
            if let (microfone, fonte) = fonteAnterior {
                try? microfone.setPreferredDataSource(fonte)
            }
            if let (categoria, modo, opcoes) = categoriaAnterior {
                try? sessaoAudio.setCategory(categoria, mode: modo, options: opcoes)
            }
        }
    }

    private nonisolated static func montarCaptura(
        lado: Lado,
        log: Logger,
        aoDetectar: @escaping @Sendable (Bool, Double) -> Void
    ) -> Result<CapturaAudio, FalhaSopro> {
        let sessaoAudio = AVAudioSession.sharedInstance()
        let comeco = CFAbsoluteTimeGetCurrent()

        do {
            try sessaoAudio.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker, .mixWithOthers])
            try sessaoAudio.setAllowHapticsAndSystemSoundsDuringRecording(true)
            try sessaoAudio.setActive(true)

            guard let microfone = sessaoAudio.availableInputs?.first(where: { $0.portType == .builtInMic }),
                  let (ladoEscolhido, escolhido) = escolherFonte(lado, em: microfone) else {
                return .failure(.semMicrofone)
            }

            let fonteAnterior: (AVAudioSessionPortDescription, AVAudioSessionDataSourceDescription?) =
                (microfone, microfone.preferredDataSource)
            if escolhido.supportedPolarPatterns?.contains(.omnidirectional) == true {
                try escolhido.setPreferredPolarPattern(.omnidirectional)
            }
            try microfone.setPreferredDataSource(escolhido)
            try sessaoAudio.setPreferredInput(microfone)
            try sessaoAudio.setPreferredInputNumberOfChannels(1)
            log.info("Ouvindo o sopro pelo microfone \(escolhido.dataSourceName, privacy: .public).")

            let motor = AVAudioEngine()
            let entrada = motor.inputNode
            let formato = entrada.outputFormat(forBus: 0)
            guard formato.sampleRate > 0, formato.channelCount >= 1 else {
                return .failure(.formatoInvalido(taxa: formato.sampleRate, canais: Int(formato.channelCount)))
            }

            let limiteDB = Sopro.limiteDB(para: ladoEscolhido)
            let analisador = AnalisadorSopro(
                taxa: formato.sampleRate,
                canais: Int(formato.channelCount),
                limiteDB: limiteDB
            )
            entrada.installTap(onBus: 0, bufferSize: 1024, format: formato,
                               block: analisador.blocoDoTap(aoDetectar))
            try motor.start()

            #if DEBUG
            let ms = Int((CFAbsoluteTimeGetCurrent() - comeco) * 1000)
            log.debug("Sopro: captura pronta em \(ms) ms.")
            #endif

            return .success(CapturaAudio(motor: motor,
                                         analisador: analisador,
                                         fonteID: escolhido.dataSourceID.intValue,
                                         lado: lado,
                                         fonteAnterior: fonteAnterior))
        } catch {
            return .failure(.audio(error.localizedDescription))
        }
    }

    private nonisolated static func desmontar(_ motor: AVAudioEngine) {
        motor.stop()
        motor.inputNode.removeTap(onBus: 0)
    }

    private nonisolated static func fonte(_ lado: Lado, em microfone: AVAudioSessionPortDescription) -> AVAudioSessionDataSourceDescription? {
        let fontes = microfone.dataSources ?? []
        switch lado {
        case .cima:
            return fontes.first { $0.location == .upper && $0.orientation == .front }
                ?? fontes.first { $0.orientation == .top }
        case .baixo:
            return fontes.first { $0.orientation == .bottom }
                ?? fontes.first { $0.location == .lower }
        }
    }

    private func receber(_ detectou: Bool, duracao: Double) {
        if detectou {
            tempoQuieto = 0
            tempoSoprando += duracao
        } else {
            tempoQuieto += duracao
            if tempoQuieto > 0.08 { tempoSoprando = 0 }
        }

        if tempoSoprando >= Sopro.duracaoMinimaDoSopro {
            tempoSoprando = 0
            tempoQuieto = 0
            aoSoprar?()
        }
    }
}

#endif

#if os(macOS)
// MAC: o sopro pelo microfone do Mac.
// No Mac não existe sessão de áudio nem "microfone de cima e de baixo": o app ouve o microfone
// escolhido em Ajustes do Sistema › Som (o do próprio Mac, ou um fone com microfone).
// O filtro é o mesmo do iPhone: vento no microfone = som forte e grave por um tempinho.
@MainActor
final class Sopro {
    static let duracaoMinimaDoSopro = 0.3

    // ⚙️ Volume mínimo para contar como sopro no Mac (dB). No iPhone é -30 (microfone de cima).
    // O microfone do Mac fica mais longe da boca, então aqui é um pouco mais sensível.
    // Mais perto de 0 = precisa soprar mais forte; mais negativo = qualquer barulho apaga.
    nonisolated static let limiteDB = -36.0

    // No Mac não muda nada (um microfone só). Fica aqui porque a Sessao avisa onde está a chama.
    var alturaDaChama = 1.0

    private let filaDeAudio = DispatchQueue(label: "AdaLovelace.Sopro.audio", qos: .userInitiated)
    private let log = Logger(subsystem: Bundle.main.bundleIdentifier ?? "AdaLovelace", category: "Sopro")
    private var motor: AVAudioEngine?
    private var observador: NSObjectProtocol?
    private var capturaID: UUID?
    private var solicitandoPermissao = false
    private var inicioAgendado: Task<Void, Never>?
    private var aoSoprar: (() -> Void)?
    private var tempoSoprando = 0.0
    private var tempoQuieto = 0.0

    func iniciar(aPartirDe instante: ContinuousClock.Instant? = nil, aoSoprar: @escaping () -> Void) {
        self.aoSoprar = aoSoprar
        guard capturaID == nil, inicioAgendado == nil, !solicitandoPermissao else { return }

        if let instante, instante > ContinuousClock.now {
            inicioAgendado = Task { [weak self] in
                try? await Task.sleep(until: instante, clock: .continuous)
                guard let self, !Task.isCancelled else { return }
                inicioAgendado = nil
                solicitarCaptura()
            }
        } else {
            solicitarCaptura()
        }
    }

    private func solicitarCaptura() {
        guard aoSoprar != nil else { return }

        switch AVAudioApplication.shared.recordPermission {
        case .granted:
            iniciarCaptura()
        case .undetermined:
            solicitandoPermissao = true
            Task { [weak self] in
                let permitiu = await AVAudioApplication.requestRecordPermission()
                guard let self else { return }
                solicitandoPermissao = false
                if permitiu, self.aoSoprar != nil { iniciarCaptura() }
            }
        default:
            log.notice("Sem permissão de microfone: o sopro não apaga a vela no Mac.")
        }
    }

    func parar() {
        aoSoprar = nil
        inicioAgendado?.cancel()
        inicioAgendado = nil
        pararCaptura()
    }

    private func iniciarCaptura() {
        let id = UUID()
        capturaID = id
        tempoSoprando = 0
        tempoQuieto = 0
        let log = self.log
        let aoDetectar: @Sendable (Bool, Double) -> Void = { [weak self] detectou, duracao in
            DispatchQueue.main.async {
                guard let self, self.capturaID == id else { return }
                self.receber(detectou, duracao: duracao)
            }
        }
        // Ligar o microfone pode demorar: fora da main, para a chama não esperar
        let filaDeAudio = self.filaDeAudio
        filaDeAudio.async { [weak self] in
            let motor = AVAudioEngine()
            let entrada = motor.inputNode
            let formato = entrada.outputFormat(forBus: 0)
            guard formato.sampleRate > 0, formato.channelCount >= 1 else {
                log.notice("Nenhum microfone disponível no Mac para detectar sopro.")
                DispatchQueue.main.async { [weak self] in self?.registrarFalha(id: id) }
                return
            }
            let analisador = AnalisadorSopro(taxa: formato.sampleRate,
                                             canais: Int(formato.channelCount),
                                             limiteDB: Sopro.limiteDB)
            entrada.installTap(onBus: 0, bufferSize: 1024, format: formato,
                               block: analisador.blocoDoTap(aoDetectar))
            do {
                try motor.start()
            } catch {
                log.error("Falha ao ligar o microfone: \(error.localizedDescription, privacy: .public)")
                entrada.removeTap(onBus: 0)
                DispatchQueue.main.async { [weak self] in self?.registrarFalha(id: id) }
                return
            }
            let pronto = SendableMotor(motor)
            DispatchQueue.main.async {
                guard let self, self.capturaID == id else {
                    // A vela apagou enquanto o microfone ligava
                    filaDeAudio.async { Sopro.desmontar(pronto.motor) }
                    return
                }
                self.motor = pronto.motor
                self.observarMudancaDeMicrofone(id: id)
            }
        }
    }

    private func registrarFalha(id: UUID) {
        if capturaID == id { capturaID = nil }
    }

    // Trocou o microfone (plugou um fone, por exemplo): liga de novo com o novo
    private func observarMudancaDeMicrofone(id: UUID) {
        guard let motor else { return }
        observador = NotificationCenter.default.addObserver(
            forName: .AVAudioEngineConfigurationChange, object: motor, queue: nil
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.capturaID == id, self.aoSoprar != nil else { return }
                self.pararCaptura()
                self.iniciarCaptura()
            }
        }
    }

    private func pararCaptura() {
        capturaID = nil
        if let observador {
            NotificationCenter.default.removeObserver(observador)
            self.observador = nil
        }
        if let motor = self.motor {
            let pronto = SendableMotor(motor)
            filaDeAudio.async { Sopro.desmontar(pronto.motor) }
        }
        motor = nil
    }

    private nonisolated static func desmontar(_ motor: AVAudioEngine) {
        motor.stop()
        motor.inputNode.removeTap(onBus: 0)
    }

    private func receber(_ detectou: Bool, duracao: Double) {
        if detectou {
            tempoQuieto = 0
            tempoSoprando += duracao
        } else {
            tempoQuieto += duracao
            if tempoQuieto > 0.08 { tempoSoprando = 0 }
        }
        if tempoSoprando >= Sopro.duracaoMinimaDoSopro {
            tempoSoprando = 0
            tempoQuieto = 0
            aoSoprar?()
        }
    }
}

// O motor de áudio passa da fila de áudio para a main (ele só é usado de um lado por vez)
private struct SendableMotor: @unchecked Sendable {
    let motor: AVAudioEngine
    init(_ motor: AVAudioEngine) { self.motor = motor }
}
#endif
