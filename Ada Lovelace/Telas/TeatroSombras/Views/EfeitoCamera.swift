import SwiftUI

nonisolated struct EfeitoCamera: GeometryEffect {
    var z: CGFloat
    var zoomFinal: CGFloat
    var alvo: CGPoint
    var tela: CGSize

    var animatableData: CGFloat {
        get { z }
        set { z = newValue }
    }

    func effectValue(size: CGSize) -> ProjectionTransform {
        let escala = pow(zoomFinal, z)
        let quanto = zoomFinal > 1 ? (escala - 1) / (zoomFinal - 1) : 0
        let dx = (tela.width / 2 - alvo.x) * quanto
        let dy = (tela.height / 2 - alvo.y) * quanto
        let t = CGAffineTransform(translationX: alvo.x + dx, y: alvo.y + dy)
            .scaledBy(x: escala, y: escala)
            .translatedBy(x: -alvo.x, y: -alvo.y)
        return ProjectionTransform(t)
    }
}
