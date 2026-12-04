import Foundation

struct RegistroDaSessao: Codable {
    var config: VelaConfig
    var estado: EstadoVela
    var queimado: TimeInterval
    var ultimoTique: Date?
    var caidos: [UUID]
}
