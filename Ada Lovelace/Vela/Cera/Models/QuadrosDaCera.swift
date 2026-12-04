import Foundation

enum QuadrosDaCera {
    static let nomes = (1...CeraPontas.porQuadro.count).map { "velaCera_\($0)" }

    static func indice(progresso: Double) -> Int {
        Int((min(max(progresso, 0), 1) * Double(nomes.count - 1)).rounded())
    }
}
