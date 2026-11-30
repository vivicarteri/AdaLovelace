import Foundation

enum JeitoDeApagar: String {
    case toque, virar, sopro
}

enum EstadoVela: String, Codable {
    case nova
    case acesa
    case apagada
    case acabou
}
