import Foundation
import OSLog

#if os(iOS)
import AVFoundation

final class SomRiscoFosforo {
    static let picoDesejado: Float = 0.5
    static let duracaoDoFade: Double = 0.02
    static let duracaoDaEmenda: Double = 0.04

    private let log = Logger(subsystem: Bundle.main.bundleIdentifier ?? "AdaLovelace", category: "SomRiscoFosforo")
    private let engine = AVAudioEngine()
    private var loop: LoopDoRisco?

    private(set) var duracao: TimeInterval = 0

    init() {
        guard let url = Bundle.main.url(forResource: "Riscando", withExtension: "m4a") else {
            log.warning("Não achei Riscando.m4a no bundle do app")
            return
        }
        do {
            let arquivo = try AVAudioFile(forReading: url)
            let taxa = arquivo.processingFormat.sampleRate
            guard let mono = PreparoDeAudio.lerEmMono(arquivo) else { return }
            duracao = Double(mono.count) / taxa
            let amostras = PreparoDeAudio.fazerLoop(Self.normalizar(mono), emenda: Int(Self.duracaoDaEmenda * taxa))
            let loop = LoopDoRisco(amostras: amostras, passoDoFade: Float(1 / (Self.duracaoDoFade * taxa)))
            guard let formato = AVAudioFormat(standardFormatWithSampleRate: taxa, channels: 1) else { return }
            let fonte = Self.criarFonte(loop)
            engine.attach(fonte)
            engine.connect(fonte, to: engine.mainMixerNode, format: formato)
            self.loop = loop
        } catch {
            log.error("Erro ao preparar Riscando.m4a: \(error.localizedDescription)")
        }
    }

    func preparar() {
        guard loop != nil, !engine.isRunning else { return }
        do {
            try engine.start()
        } catch {
            log.error("Erro ao ligar o som do risco: \(error.localizedDescription)")
        }
    }

    func tocar(volume: Float) {
        preparar()
        loop?.volumeAlvo = max(0, min(1, volume))
    }

    func silenciar() {
        loop?.volumeAlvo = 0
    }

    func desligar() {
        silenciar()
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(0.1))
            guard let self, (self.loop?.volumeAlvo ?? 0) == 0 else { return }
            self.engine.stop()
        }
    }

    private static func normalizar(_ amostras: [Float]) -> [Float] {
        let pico = amostras.reduce(0) { max($0, abs($1)) }
        guard pico > 0 else { return amostras }
        let ganho = picoDesejado / pico
        return amostras.map { $0 * ganho }
    }

    private nonisolated static func criarFonte(_ loop: LoopDoRisco) -> AVAudioSourceNode {
        AVAudioSourceNode { silencio, _, quadros, listaDeBuffers in
            loop.preencher(quadros: Int(quadros), listaDeBuffers: listaDeBuffers, silencio: silencio)
        }
    }
}

private nonisolated final class LoopDoRisco: @unchecked Sendable {
    private let amostras: [Float]
    private let passoDoFade: Float
    private var posicao = 0
    private var volume: Float = 0
    var volumeAlvo: Float = 0

    init(amostras: [Float], passoDoFade: Float) {
        self.amostras = amostras
        self.passoDoFade = passoDoFade
    }

    func preencher(quadros: Int, listaDeBuffers: UnsafeMutablePointer<AudioBufferList>,
                   silencio: UnsafeMutablePointer<ObjCBool>) -> OSStatus {
        let buffers = UnsafeMutableAudioBufferListPointer(listaDeBuffers)
        let alvo = volumeAlvo
        if volume == 0 && alvo == 0 {
            for buffer in buffers {
                if let dados = buffer.mData { memset(dados, 0, Int(buffer.mDataByteSize)) }
            }
            silencio.pointee = true
            return noErr
        }
        let total = amostras.count
        for quadro in 0..<quadros {
            if volume < alvo { volume = min(alvo, volume + passoDoFade) }
            else if volume > alvo { volume = max(alvo, volume - passoDoFade) }
            let valor = total > 0 ? amostras[posicao] * volume : 0
            if total > 0 { posicao = (posicao + 1) % total }
            for buffer in buffers {
                buffer.mData?.assumingMemoryBound(to: Float.self)[quadro] = valor
            }
        }
        return noErr
    }
}
#endif
