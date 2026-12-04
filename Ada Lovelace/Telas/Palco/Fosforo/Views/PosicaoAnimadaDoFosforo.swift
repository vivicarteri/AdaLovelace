import SwiftUI

struct PosicaoAnimadaDoFosforo: ViewModifier, Animatable {
    var cabeca: CGPoint
    var fonteDaFumaca: FonteDaFumacaDoFosforo

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(cabeca.x, cabeca.y) }
        set { cabeca = CGPoint(x: newValue.first, y: newValue.second) }
    }

    func body(content: Content) -> some View {
        fonteDaFumaca.mover(cabeca: cabeca)
        return content.position(x: cabeca.x, y: cabeca.y + MedidasDoFosforo.desvioDoCentro)
    }
}
