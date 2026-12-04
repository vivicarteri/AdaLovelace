import SwiftUI

enum CamadaDaSombra: CaseIterable {
    case ceu, arvoresDeTras, arvoresDaFrente, arbustos

    var borrao: CGFloat {
        switch self {
        case .ceu: 3
        case .arvoresDeTras: 5
        case .arvoresDaFrente: 4.5
        case .arbustos: 5.5
        }
    }

    var opacidade: Double {
        switch self {
        case .ceu: 0.82
        case .arvoresDeTras: 0.3
        case .arvoresDaFrente: 0.42
        case .arbustos: 0.55
        }
    }

    var escala: CGFloat { 0.82 }

    var ancoraY: CGFloat { 1.0 }

    static var topoDoCeu: CGFloat {
        CamadaDaSombra.ceu.ancoraY + (Floresta.topoDasSombras - CamadaDaSombra.ceu.ancoraY) * CamadaDaSombra.ceu.escala
    }

    static func tremorHorizontal(em t: Double) -> CGFloat {
        let deslocamento = sin(t * 0.7 + 1.3) * 0.6 + sin(t * 1.2 + 0.7) * 0.4
        return 0.3 * CGFloat(deslocamento)
    }
}
