import SwiftUI
import Combine

final class SessaoVela: ObservableObject {
    static let doApp = SessaoVela()

    static var velocidadeDeTeste: Double {
        #if DEBUG
        let padrao = UserDefaults.standard
        guard padrao.bool(forKey: Chaves.acelerarTempo) else { return 1 }
        let escolhida = padrao.double(forKey: Chaves.velocidadeDoTempo)
        return min(20, max(2, escolhida == 0 ? 2 : escolhida))
        #else
        return 1
        #endif
    }

    static var velocidade: Double { velocidadeDeTeste }

    static let aceleracaoAoGirar: Double = 2

    static let silencioDepoisDeMexer: TimeInterval = 0.8
    private static let intervaloAntesDoSopro: Duration = .milliseconds(200)

    @Published var config = VelaConfig() { didSet { if !restaurando { salvar() } } }
    @Published private(set) var estado: EstadoVela = .nova { didSet { atualizarSopro(); manterTelaAcesa() } }
    @Published private(set) var progresso: Double = 0
    @Published private(set) var caidos: Set<UUID> = []
    @Published private(set) var apagouEm: Date?
    @Published var foraDaCaixa = false { didSet { atualizarSopro(); atualizarAmbiente() } }
    @Published private(set) var derretendoRapido = false
    @Published private(set) var derretimentoAcelerado = false

    static let segundosParaDerreterTudo: Double = 4

    let movimento = Movimento()
    let haptics = Haptics()
    private let ambiente = SomAmbiente()
    private let sopro = Sopro()
    private var inicioPermitidoDoSopro: ContinuousClock.Instant?
    private var cenaAtiva = false

    private var queimado: TimeInterval = 0
    private var ultimoTique: Date?
    private var ultimoSalvo = Date.distantPast
    private var ativo = false
    private var restaurando = false
    private var observadores = Set<AnyCancellable>()
    private let relogio = RelogioDaVela()

    private lazy var efeitos = EfeitosDaSessao(haptics: haptics, movimento: movimento)

    init() {
        carregar()

        movimento.$invertido
            .removeDuplicates()
            .sink { [weak self] invertido in
                if invertido { self?.apagar(jeito: .virar) }
            }
            .store(in: &observadores)
    }

    private func atualizarRelogio() {
        let precisa = ativo && (estado == .acesa || (derretendoRapido && estado == .apagada))
        relogio.atualizar(ativo: precisa) { [weak self] in self?.tique() }
    }

    func acender() {
        guard estado == .nova || estado == .apagada else { return }
        inicioPermitidoDoSopro = ContinuousClock.now.advanced(by: Self.intervaloAntesDoSopro)
        estado = .acesa
        apagouEm = nil
        ultimoTique = Date()
        haptics.acender()
        RelogioDaHistoria.acender()
        movimento.fixarReferencia()
        efeitos.ligarVibracaoDaChama()
        atualizarAmbiente()
        AvisoDeFim.pedirPermissao()
        efeitos.anunciar("Vela acesa")
        atualizarRelogio()
        salvar()
    }

    func apagar(jeito: JeitoDeApagar) {
        guard estado == .acesa else { return }
        HistoricoDeApagamento.registrar(jeito, movimentoLigado: movimentoLigado)
        tique()
        guard estado == .acesa else { return }
        estado = .apagada
        derretimentoAcelerado = false
        RelogioDaHistoria.pausar()
        ultimoTique = derretendoRapido ? Date() : nil
        apagouEm = Date()
        movimento.soltarReferencia()
        efeitos.desligarVibracaoDaChama()
        haptics.apagar()
        ambiente.pararTudo()
        efeitos.anunciar("Vela apagada. Para continuar, acenda de novo.")
        atualizarRelogio()
        salvar()
    }

    func comecarADerreter() {
        guard estado == .acesa || estado == .apagada, !derretendoRapido else { return }
        tique()
        derretendoRapido = true
        if ultimoTique == nil { ultimoTique = Date() }
        let falta = max(0.3, (1 - progresso) * SessaoVela.segundosParaDerreterTudo)
        haptics.iniciarSegurar(duracao: falta)
        atualizarRelogio()
    }

    func pararDeDerreter() {
        guard derretendoRapido else { return }
        tique()
        derretendoRapido = false
        haptics.cancelarSegurar()
        if estado == .apagada { ultimoTique = nil }
        atualizarRelogio()
        salvar()
    }

    func alternarDerretimentoAcelerado() {
        guard estado == .acesa || derretimentoAcelerado else { return }
        tique()
        derretimentoAcelerado.toggle()
        efeitos.anunciar(derretimentoAcelerado ? "A vela está derretendo mais rápido"
                                       : "A vela voltou ao ritmo normal")
    }

    func derreterAteOFim() {
        guard estado == .acesa || estado == .apagada else { return }
        derretendoRapido = false
        haptics.cancelarSegurar()
        queimado = config.duracao
        atualizarProgresso(comSom: true)
    }

    func descartar() {
        RelogioDaHistoria.zerar()
        movimento.soltarReferencia()
        efeitos.desligarVibracaoDaChama()
        ambiente.pararTudo()
        estado = .nova
        derretimentoAcelerado = false
        queimado = 0
        progresso = 0
        caidos = []
        ultimoTique = nil
        apagouEm = nil
        foraDaCaixa = false
        config = VelaConfig()
        atualizarRelogio()
        efeitos.anunciar("Vela nova")
    }

    private func manterTelaAcesa() {
        #if canImport(UIKit)
        guard cenaAtiva else { return }
        UIApplication.shared.isIdleTimerDisabled = estado == .acesa
        #endif
    }

    func mudouFase(_ fase: ScenePhase) {
        cenaAtiva = fase == .active
        manterTelaAcesa()
        defer { atualizarSopro() }
        switch fase {
        case .active:
            guard !ativo else { return }
            ativo = true
            if movimentoLigado { movimento.iniciar() }
            haptics.ligarMotor()
            AvisoDeFim.cancelar()
            tique()
            if estado == .acesa {
                RelogioDaHistoria.acender()
                movimento.fixarReferencia()
                efeitos.ligarVibracaoDaChama()
                atualizarAmbiente()
            }
            atualizarRelogio()
        case .background:
            pararDeDerreter()
            ativo = false
            atualizarRelogio()
            tique()
            salvar()
            if estado == .acesa {
                AvisoDeFim.agendar(daquiA: max(0, config.duracao - queimado) / max(SessaoVela.velocidade, 0.01))
            }
            movimento.parar()
            ambiente.pararTudo()
            efeitos.desligarVibracaoDaChama()
            haptics.desligarMotor()
        default:
            break
        }
    }

    func atualizarMovimento() {
        if movimentoLigado && ativo {
            movimento.iniciar()
        } else {
            movimento.parar()
            movimento.zerar()
        }
    }

    private var movimentoLigado: Bool {
        #if os(macOS)
        false
        #else
        Chaves.ligado(Chaves.movimento)
        #endif
    }
    func atualizarSopro() {
        let habilitado = UserDefaults.standard.object(forKey: Chaves.apagarSoprando) as? Bool ?? true
        if cenaAtiva && estado == .acesa && habilitado && !foraDaCaixa {
            sopro.iniciar(aPartirDe: inicioPermitidoDoSopro) { [weak self] in
                guard let self else { return }
                guard Date().timeIntervalSince(self.movimento.sacudiuEm) > SessaoVela.silencioDepoisDeMexer else { return }
                self.apagar(jeito: .sopro)
            }
        } else {
            sopro.parar()
        }
    }

    func chamaMudouDeLugar(_ altura: Double) {
        sopro.alturaDaChama = altura
    }

    func atualizarAmbiente() {
        let acesa = estado == .acesa && ativo
        if acesa && Chaves.ligado(Chaves.somFosforoEChama) {
            ambiente.pavio.tocar(longe: foraDaCaixa)
        } else {
            ambiente.pavio.parar()
        }
    }

    private func tique() {
        let derretendo = derretendoRapido && estado == .apagada
        guard estado == .acesa || derretendo, let ultimo = ultimoTique else { return }
        let agora = Date()
        let passou = agora.timeIntervalSince(ultimo)
        if derretendoRapido {
            queimado += passou * config.duracao / SessaoVela.segundosParaDerreterTudo
        } else {
            let inclinacao = derretimentoAcelerado ? 1 : movimento.inclinacao
            let fator = 1 + (SessaoVela.aceleracaoAoGirar - 1) * inclinacao
            queimado += passou * SessaoVela.velocidade * fator
        }
        ultimoTique = agora

        if estado == .acesa {
            efeitos.cuidarDaVibracaoDaChama(agora: agora)
        }
        atualizarProgresso(comSom: true)

        if agora.timeIntervalSince(ultimoSalvo) > 2 { salvar() }
    }

    private func atualizarProgresso(comSom: Bool) {
        progresso = min(1, queimado / config.duracao)

        let novos = config.enfeites.filter { !caidos.contains($0.id) && config.caiu($0, progresso: progresso) }
        if !novos.isEmpty {
            caidos.formUnion(novos.map(\.id))
            if comSom { efeitos.agendarBatidas(novos, posicao: config.posicaoSlider) }
        }

        if progresso >= 1 { terminar(comSom: comSom) }
    }

    private func terminar(comSom: Bool) {
        guard estado != .acabou else { return }
        estado = .acabou
        derretimentoAcelerado = false
        RelogioDaHistoria.pausar()
        ultimoTique = nil
        if derretendoRapido {
            derretendoRapido = false
            haptics.cancelarSegurar()
        }
        atualizarRelogio()
        movimento.soltarReferencia()
        efeitos.desligarVibracaoDaChama()
        ambiente.pararTudo()
        if comSom {
            haptics.fim()
        }
        salvar()
    }

    private func salvar() {
        ultimoSalvo = Date()
        let salvo = RegistroDaSessao(config: config, estado: estado, queimado: queimado,
                          ultimoTique: ultimoTique, caidos: Array(caidos))
        PersistenciaDaSessao.salvar(salvo)
    }

    private func carregar() {
        guard let salvo = PersistenciaDaSessao.carregar() else { return }
        restaurando = true
        defer { restaurando = false }
        config = salvo.config
        estado = salvo.estado
        queimado = salvo.queimado
        caidos = Set(salvo.caidos)

        if estado == .acesa, let antes = salvo.ultimoTique {
            queimado += Date().timeIntervalSince(antes) * SessaoVela.velocidade
            ultimoTique = Date()
        }
        progresso = min(1, queimado / config.duracao)
        caidos.formUnion(config.enfeites.filter { config.caiu($0, progresso: progresso) }.map(\.id))
        if progresso >= 1 && estado == .acesa {
            estado = .acabou
            ultimoTique = nil
        }
        if estado == .apagada { apagouEm = .distantPast }
    }
}
