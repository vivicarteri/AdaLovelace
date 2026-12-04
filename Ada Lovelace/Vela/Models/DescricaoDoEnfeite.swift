import Foundation

enum DescricaoDoEnfeite {
    static func altura(_ altura: Double) -> String {
        switch altura {
        case 0.66...: return "perto do topo"
        case 0.34...: return "na metade"
        default: return "perto da base"
        }
    }

    static func lado(_ lado: Double) -> String {
        lado < 0 ? "lado esquerdo" : "lado direito"
    }

    static func nome(_ tipo: TipoEnfeite) -> String {
        tipo == .alfinete ? "Alfinete" : "Penduricalho"
    }

    static func desenho(_ estilo: Int) -> String {
        switch estilo {
        case 0: "estrela"
        case 1: "coração"
        default: "bolinha"
        }
    }

    static func nome(_ tipo: TipoEnfeite, estilo: Int) -> String {
        tipo == .alfinete ? "Alfinete de \(desenho(estilo))" : nome(tipo)
    }
}

enum LugarNaVela: CaseIterable {
    case topo, metade, base

    var altura: Double {
        switch self {
        case .topo: 0.85
        case .metade: 0.5
        case .base: 0.15
        }
    }

    var texto: String {
        switch self {
        case .topo: "perto do topo da vela"
        case .metade: "na metade da vela"
        case .base: "perto da base da vela"
        }
    }
}
