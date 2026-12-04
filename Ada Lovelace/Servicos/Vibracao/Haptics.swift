import Foundation
import OSLog

#if os(iOS)
import CoreHaptics
import AVFoundation

final class Haptics {
    let suportado = CHHapticEngine.capabilitiesForHardware().supportsHaptics

    static let tempoQueda: TimeInterval = 0.45

    static let forcaDoTiqueDeSoltar: Float = 0.3
    static let nitidezDoTiqueDeSoltar: Float = 0.7

    private let log = Logger(subsystem: Bundle.main.bundleIdentifier ?? "AdaLovelace", category: "Haptics")
    private var engine: CHHapticEngine?
    private var precisaLigar = true
    private var players: [String: CHHapticPatternPlayer] = [:]
    private var batida: [String: Any]?
    private var batidasAgendadas: [CHHapticPatternPlayer] = []
    private var chama: CHHapticAdvancedPatternPlayer?
    private var chamaTocando = false
    private var segurar: CHHapticAdvancedPatternPlayer?
    private let audio = SonsHapticos()
    private let somRiscoFosforo = SomRiscoFosforo()

    init() {
        criarMotor()
    }

    private func criarMotor() {
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: [.mixWithOthers])
        audio.preparar(incluirSonsSemVibracao: !suportado)
        guard suportado else { return }
        do {
            let motor = try CHHapticEngine(audioSession: .sharedInstance())

            motor.stoppedHandler = { [weak self] _ in
                Task { @MainActor [weak self] in
                    self?.precisaLigar = true
                }
            }

            motor.resetHandler = { [weak self] in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    self.precisaLigar = true
                    self.carregarPadroes()
                    if self.chamaTocando { self.iniciarChama() }
                }
            }

            engine = motor
            try ligarSePreciso()
            carregarPadroes()
        } catch {
            log.error("Erro ao criar o motor de vibração: \(error.localizedDescription)")
        }
    }

    private func ligarSePreciso() throws {
        guard let engine, precisaLigar else { return }
        try engine.start()
        precisaLigar = false
    }

    func ligarMotor() {
        try? ligarSePreciso()
    }

    func desligarMotor() {
        pararChama()
        cancelarSegurar()
        precisaLigar = true
        engine?.stop { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.precisaLigar = true
            }
        }
    }

    private func carregarPadroes() {
        guard let engine else { return }
        for nome in ["Acender", "Apagar", "Fim"] {
            if let padrao = PadroesHapticos.padrao(nome) {
                players[nome] = try? engine.makePlayer(with: padrao)
            }
        }
        batida = PadroesHapticos.dicionarioDoPadrao("Prego", aPartirDe: Self.tempoQueda)
        if let padrao = PadroesHapticos.padrao("Chama") {
            chama = try? engine.makeAdvancedPlayer(with: padrao)
            chama?.loopEnabled = true
        }
    }

    private func tocar(_ nome: String, forca: Float = 1, volume: Float = 1) {
        guard suportado else {
            audio.tocarSemVibracao(nome, volume: volume)
            return
        }
        guard let player = players[nome] else { return }
        let f = max(0, min(1, forca))
        let v = max(0, min(1, volume))
        do {
            try ligarSePreciso()
            try player.sendParameters([
                CHHapticDynamicParameter(parameterID: .hapticIntensityControl, value: f, relativeTime: 0),
                CHHapticDynamicParameter(parameterID: .audioVolumeControl, value: v, relativeTime: 0)
            ], atTime: CHHapticTimeImmediate)
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            log.error("Erro ao tocar \(nome, privacy: .public): \(error.localizedDescription)")
        }
    }

    private func tocarBatida(forca: Float, depois atraso: TimeInterval) {
        guard suportado, let engine, var dicionario = batida else { return }
        var partes = dicionario["Pattern"] as? [[String: Any]] ?? []
        partes.insert(["Parameter": ["ParameterID": "HapticIntensityControl", "Time": 0.0,
                                     "ParameterValue": Double(max(0, min(1, forca)))]], at: 0)
        dicionario["Pattern"] = partes
        guard let padrao = PadroesHapticos.criarPadrao(dicionario, nome: "Prego") else { return }
        do {
            try ligarSePreciso()
            let player = try engine.makePlayer(with: padrao)
            try player.start(atTime: engine.currentTime + max(0, atraso))
            batidasAgendadas.append(player)
            Task { [weak self] in
                try? await Task.sleep(for: .seconds(max(0, atraso) + 1))
                self?.batidasAgendadas.removeAll { $0 === player }
            }
        } catch {
            log.error("Erro ao tocar a batida do alfinete: \(error.localizedDescription)")
        }
    }

    private func toque(forca: Float, nitidez: Float) {
        guard suportado, let engine else { return }
        do {
            try ligarSePreciso()
            let evento = CHHapticEvent(eventType: .hapticTransient, parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: max(0, min(1, forca))),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: max(0, min(1, nitidez)))
            ], relativeTime: 0)
            try engine.makePlayer(with: CHHapticPattern(events: [evento], parameters: []))
                .start(atTime: CHHapticTimeImmediate)
        } catch {
            log.error("Erro na vibração curta: \(error.localizedDescription)")
        }
    }

    private var volumeFosforoEChama: Float {
        Chaves.ligado(Chaves.somFosforoEChama) ? 1 : 0
    }

    func acender() { tocar("Acender", volume: 0) }

    static let volumeDoApagar: Float = 0.5

    func apagar() { tocar("Apagar", volume: volumeFosforoEChama * Self.volumeDoApagar) }

    func fim() { tocar("Fim") }

    func prego(forca: Float, depois atraso: TimeInterval) {
        let f = max(0, min(1, forca))
        queda(vibracao: 0.7 + 0.3 * f, volume: 0.4 + 0.6 * f, depois: atraso)
    }

    func caiuNoPote(depois atraso: TimeInterval) {
        queda(vibracao: 0.55, volume: 0.25, depois: atraso)
    }

    private func queda(vibracao: Float, volume: Float, depois atraso: TimeInterval) {
        toque(forca: Self.forcaDoTiqueDeSoltar * vibracao, nitidez: Self.nitidezDoTiqueDeSoltar)
        tocarBatida(forca: vibracao, depois: atraso)
        if Chaves.ligado(Chaves.somObjetos) {
            audio.tocarPrego(volume: volume, depois: atraso)
        }
    }

    func tique() { toque(forca: 0.7, nitidez: 0.55) }

    var duracaoDoRisco: TimeInterval { somRiscoFosforo.duracao }

    func prepararSomRiscoFosforo() { somRiscoFosforo.preparar() }

    func tocarSomRiscoFosforo(volume: Float) {
        guard volumeFosforoEChama > 0 else { somRiscoFosforo.silenciar(); return }
        somRiscoFosforo.tocar(volume: volume)
    }

    func silenciarSomRiscoFosforo() { somRiscoFosforo.silenciar() }

    func cancelarSomRiscoFosforo() { somRiscoFosforo.desligar() }

    func acenderFosforo() {
        somRiscoFosforo.silenciar()
        tocar("Acender", volume: volumeFosforoEChama)
    }

    func raspar(lentidao: Float = 0) {
        let l = max(0, min(1, lentidao))
        toque(forca: 0.85 + 0.15 * l, nitidez: 0.2 * (1 - l))
    }

    func iniciarSegurar(duracao: TimeInterval) {
        guard suportado, duracao > 0, let engine else { return }
        cancelarSegurar()
        do {
            try ligarSePreciso()
            let continua = CHHapticEvent(eventType: .hapticContinuous, parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 1),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.3)
            ], relativeTime: 0, duration: duracao)
            let crescendo = CHHapticParameterCurve(parameterID: .hapticIntensityControl, controlPoints: [
                .init(relativeTime: 0, value: 0.1),
                .init(relativeTime: duracao, value: 1)
            ], relativeTime: 0)
            let player = try engine.makeAdvancedPlayer(with: CHHapticPattern(events: [continua], parameterCurves: [crescendo]))
            try player.start(atTime: CHHapticTimeImmediate)
            segurar = player
        } catch {
            log.error("Erro na vibração de segurar: \(error.localizedDescription)")
        }
    }

    func cancelarSegurar() {
        try? segurar?.stop(atTime: CHHapticTimeImmediate)
        segurar = nil
    }

    func iniciarChama() {
        guard suportado, let chama else { return }
        do {
            try ligarSePreciso()
            try chama.sendParameters([
                CHHapticDynamicParameter(parameterID: .hapticIntensityControl, value: 0.35, relativeTime: 0)
            ], atTime: 0)
            try chama.start(atTime: CHHapticTimeImmediate)
            chamaTocando = true
        } catch {
            log.error("Erro na chama: \(error.localizedDescription)")
        }
    }

    func atualizarChama(inclinacao: Float) {
        guard suportado, chamaTocando, let chama else { return }
        let forca = 0.35 + 0.45 * max(0, min(1, inclinacao))
        try? chama.sendParameters([
            CHHapticDynamicParameter(parameterID: .hapticIntensityControl, value: forca, relativeTime: 0)
        ], atTime: 0)
    }

    func pararChama() {
        chamaTocando = false
        try? chama?.stop(atTime: CHHapticTimeImmediate)
    }
}

#else

final class Haptics {
    let suportado = false
    static let tempoQueda: TimeInterval = 0.45
    func ligarMotor() {}
    func desligarMotor() {}
    func acender() {}
    var duracaoDoRisco: TimeInterval { 0.68 }
    func prepararSomRiscoFosforo() {}
    func tocarSomRiscoFosforo(volume: Float) {}
    func silenciarSomRiscoFosforo() {}
    func cancelarSomRiscoFosforo() {}
    func acenderFosforo() {}
    func apagar() {}
    func fim() {}
    func prego(forca: Float, depois atraso: TimeInterval) {}
    func caiuNoPote(depois atraso: TimeInterval) {}
    func tique() {}
    func raspar(lentidao: Float = 0) {}
    func iniciarSegurar(duracao: TimeInterval) {}
    func cancelarSegurar() {}
    func iniciarChama() {}
    func atualizarChama(inclinacao: Float) {}
    func pararChama() {}
}

#endif
