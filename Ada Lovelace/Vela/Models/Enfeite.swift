import Foundation
import CoreGraphics

enum TipoEnfeite: String, Codable, CaseIterable {
    case alfinete, penduricalho

    var nome: String { self == .alfinete ? "alfinete" : "penduricalho" }
}

struct Enfeite: Identifiable, Codable, Equatable {
    var id = UUID()
    var tipo: TipoEnfeite
    var altura: Double
    var lado: Double
    var estilo: Int? = nil

    var desenho: Int { estilo ?? Int(id.uuid.0) % Enfeite.quantosEstilos }
    static let quantosEstilos = 3
}

struct Marca: Identifiable, Codable, Equatable {
    var id = UUID()
    var altura: Double
    var lado: Double
}
