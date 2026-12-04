import CoreGraphics

struct EnfeiteEmArraste {
    var tipo: TipoEnfeite
    var ponto: CGPoint
    var tiradoDe: Enfeite?
    var daCaixinha: Int? = nil
    var estilo = 0
    var caindo = false
    var giro: Double = 0
    var visivel = true
}
