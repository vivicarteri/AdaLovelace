import Foundation
import AVFoundation
import OSLog

nonisolated enum PreparoDeAudio {
    static func lerEmMono(_ arquivo: AVAudioFile) -> [Float]? {
        let quadros = AVAudioFrameCount(arquivo.length)
        guard quadros > 0,
              let buffer = AVAudioPCMBuffer(pcmFormat: arquivo.processingFormat, frameCapacity: quadros),
              (try? arquivo.read(into: buffer)) != nil,
              let canais = buffer.floatChannelData else { return nil }
        let n = Int(buffer.frameLength)
        let numeroDeCanais = Int(buffer.format.channelCount)
        var mono = [Float](repeating: 0, count: n)
        for canal in 0..<numeroDeCanais {
            let dados = canais[canal]
            for i in 0..<n { mono[i] += dados[i] / Float(numeroDeCanais) }
        }
        return mono
    }

    static func fazerLoop(_ amostras: [Float], emenda: Int) -> [Float] {
        let n = amostras.count
        let x = min(emenda, n / 4)
        guard x > 0 else { return amostras }
        var saida = Array(amostras[0..<(n - x)])
        for i in 0..<x {
            let t = Float(i) / Float(x)
            let entra = sin(t * .pi / 2)
            let sai = cos(t * .pi / 2)
            saida[i] = amostras[i] * entra + amostras[n - x + i] * sai
        }
        return saida
    }

    static func lerLoop(_ url: URL, emenda: Double) -> (amostras: [Float], taxa: Double)? {
        guard let arquivo = try? AVAudioFile(forReading: url),
              let mono = lerEmMono(arquivo) else { return nil }
        let taxa = arquivo.processingFormat.sampleRate
        return (fazerLoop(mono, emenda: Int(emenda * taxa)), taxa)
    }
}
