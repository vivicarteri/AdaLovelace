import Foundation
import AVFoundation
import OSLog

final class SomDoPavio {
    static let volumePerto: Float = 0.15
    static let volumeLonge: Float = 0.06
    static let duracaoDaRampa: Double = 0.6
    static let duracaoDaEntrada: Double = 1.0
    static let duracaoDaSaida: Double = 0.4
    static let duracaoDaEmenda: Double = 1.5

    private let log = Logger(subsystem: Bundle.main.bundleIdentifier ?? "AdaLovelace", category: "SomDoPavio")
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private var buffer: AVAudioPCMBuffer?
    private var carregando = false
    private var deveTocar = false
    private var volumeAlvo: Float = volumePerto
    private var rampa: Task<Void, Never>?
    private var observadorDeConfiguracao: NSObjectProtocol?

    init() {
        engine.attach(player)
        observadorDeConfiguracao = NotificationCenter.default.addObserver(
            forName: .AVAudioEngineConfigurationChange, object: engine, queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in self?.religar() }
        }
    }

    deinit {
        if let observadorDeConfiguracao {
            NotificationCenter.default.removeObserver(observadorDeConfiguracao)
        }
    }

    func tocar(longe: Bool) {
        volumeAlvo = longe ? Self.volumeLonge : Self.volumePerto
        if deveTocar {
            rampa(para: volumeAlvo, duracao: Self.duracaoDaRampa)
            return
        }
        deveTocar = true
        if let buffer { comecar(buffer) } else { carregar() }
    }

    func parar() {
        guard deveTocar else { return }
        deveTocar = false
        rampa(para: 0, duracao: Self.duracaoDaSaida) { [weak self] in
            guard let self, !self.deveTocar else { return }
            self.player.stop()
            self.engine.stop()
        }
    }

    func religar() {
        guard deveTocar, let buffer else { return }
        player.stop()
        comecar(buffer)
    }

    private func carregar() {
        guard !carregando else { return }
        guard let url = Bundle.main.url(forResource: "FirePlace", withExtension: "m4a") else {
            log.warning("Não achei FirePlace.m4a no bundle do app")
            return
        }
        carregando = true
        let emenda = Self.duracaoDaEmenda
        Task.detached(priority: .utility) { [weak self] in
            let loop = PreparoDeAudio.lerLoop(url, emenda: emenda)
            await self?.montar(loop)
        }
    }

    private func montar(_ loop: (amostras: [Float], taxa: Double)?) {
        carregando = false
        guard let loop, !loop.amostras.isEmpty,
              let formato = AVAudioFormat(standardFormatWithSampleRate: loop.taxa, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: formato, frameCapacity: AVAudioFrameCount(loop.amostras.count)),
              let canal = buffer.floatChannelData?[0] else {
            log.error("Não consegui preparar o loop do pavio")
            return
        }
        buffer.frameLength = AVAudioFrameCount(loop.amostras.count)
        loop.amostras.withUnsafeBufferPointer { origem in
            if let base = origem.baseAddress { canal.update(from: base, count: origem.count) }
        }
        engine.connect(player, to: engine.mainMixerNode, format: formato)
        self.buffer = buffer
        if deveTocar { comecar(buffer) }
    }

    private func comecar(_ buffer: AVAudioPCMBuffer) {
        do {
            if !engine.isRunning { try engine.start() }
        } catch {
            log.error("Erro ao ligar o som do pavio: \(error.localizedDescription)")
            return
        }
        if !player.isPlaying {
            player.volume = 0
            player.scheduleBuffer(buffer, at: nil, options: .loops)
            player.play()
        }
        rampa(para: volumeAlvo, duracao: Self.duracaoDaEntrada)
    }

    private func rampa(para alvo: Float, duracao: Double, depois: (() -> Void)? = nil) {
        rampa?.cancel()
        let inicio = player.volume
        let passos = max(1, Int(duracao / 0.02))
        rampa = Task { [weak self] in
            for i in 1...passos {
                try? await Task.sleep(for: .seconds(0.02))
                guard !Task.isCancelled, let self else { return }
                self.player.volume = inicio + (alvo - inicio) * Float(i) / Float(passos)
            }
            depois?()
        }
    }
}
