import SwiftUI

struct FosforoNoPalcoView: View {
    let aceso: Bool
    let cabeca: CGPoint
    let aceitaArraste: Bool
    let fonteDaFumaca: FonteDaFumacaDoFosforo
    let aoArrastar: (DragGesture.Value) -> Void
    let aoSoltar: (DragGesture.Value) -> Void

    var body: some View {
        FosforoView(aceso: aceso)
            .rotationEffect(MedidasDoFosforo.inclinacao, anchor: MedidasDoFosforo.pivo)
            .contentShape(Rectangle().inset(by: -16))
            .cursorDeArraste()
            .allowsHitTesting(aceitaArraste)
            .gesture(GestoDoFosforo(aoArrastar: aoArrastar, aoSoltar: aoSoltar).gesto)
            .modifier(PosicaoAnimadaDoFosforo(cabeca: cabeca, fonteDaFumaca: fonteDaFumaca))
            .transition(.scale(scale: 0.3, anchor: .bottom).combined(with: .opacity))
            .accessibilityHidden(true)
    }
}
