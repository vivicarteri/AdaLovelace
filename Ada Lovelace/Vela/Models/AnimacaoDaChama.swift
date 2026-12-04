import Foundation

enum AnimacaoDaChama {
    private static let sequencia = [3, 1, 2, 1, 3, 6, 4, 5, 4, 6]

    static func escala(em t: Double, reduzirMovimento: Bool) -> Double {
        1 + (reduzirMovimento ? 0 : 0.06 * sin(t * 11) + 0.04 * sin(t * 17.3))
    }

    static func angulo(em t: Double, base: Double, reduzirMovimento: Bool) -> Double {
        base + (reduzirMovimento ? 0 : 0.04 * sin(t * 7))
    }

    static func quadroDaChama(em t: TimeInterval, reduzirMovimento: Bool) -> String {
        guard !reduzirMovimento else { return "velaChama" }
        let passo = Int(max(0, t) * ArteAnimada.fpsPadrao) % Self.sequencia.count
        let nome = "velaChama_\(Self.sequencia[passo])"
        return arteExiste(nome) ? nome : "velaChama"
    }
}
