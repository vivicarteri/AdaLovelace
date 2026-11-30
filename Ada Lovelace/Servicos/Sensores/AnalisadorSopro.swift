import Foundation
import AVFoundation

nonisolated final class AnalisadorSopro: @unchecked Sendable {
    private let taxa: Double
    private let coeficiente: Float
    private let lock = NSLock()
    private var limiteDB: Float
    private var filtro: [Float]

    init(taxa: Double, canais: Int, limiteDB: Double) {
        let taxaSegura = max(1, taxa)
        self.taxa = taxaSegura
        coeficiente = Float(exp(-2 * Double.pi * 300 / taxaSegura))
        self.limiteDB = Float(limiteDB)
        filtro = Array(repeating: 0, count: max(1, canais))
    }

    func definirLimiteDB(_ novoLimite: Double) {
        lock.lock()
        limiteDB = Float(novoLimite)
        lock.unlock()
    }

    func blocoDoTap(_ entregar: @escaping @Sendable (Bool, Double) -> Void) -> AVAudioNodeTapBlock {
        { [self] buffer, _ in
            guard let dados = buffer.floatChannelData, buffer.frameLength > 0, taxa > 0 else { return }
            let quadros = Int(buffer.frameLength)
            let canaisDisponiveis = min(filtro.count, Int(buffer.format.channelCount))
            guard canaisDisponiveis > 0 else { return }

            lock.lock()
            let limiteAtual = limiteDB
            lock.unlock()

            var detectou = false

            for canal in 0..<canaisDisponiveis {
                let amostras = dados[canal]
                var grave = filtro[canal]
                var energia: Float = 0
                var energiaGrave: Float = 0
                for quadro in 0..<quadros {
                    let amostra = amostras[quadro * buffer.stride]
                    grave = (1 - coeficiente) * amostra + coeficiente * grave
                    energia += amostra * amostra
                    energiaGrave += grave * grave
                }
                filtro[canal] = grave
                let rms = (energia / Float(quadros)).squareRoot()
                let db = 20 * log10(max(rms, 0.000_001))
                let proporcaoGrave = energia > 0 ? (energiaGrave / energia).squareRoot() : 0
                if db >= limiteAtual, proporcaoGrave > 0.45 { detectou = true }
            }

            entregar(detectou, Double(quadros) / taxa)
        }
    }
}
