import SwiftUI

struct GestoDoAtelie {
    let modelo: AtelieViewModel
    let layout: LayoutAtelie

    func arrasto(tipo: TipoEnfeite, tiradoDe: Enfeite?, daCaixinha: Int? = nil) -> some Gesture {
        DragGesture(minimumDistance: 2, coordinateSpace: .named("atelie"))
            .onChanged { valor in
                modelo.arrastar(tipo: tipo, tiradoDe: tiradoDe, daCaixinha: daCaixinha, location: valor.location)
            }
            .onEnded { _ in modelo.soltar(layout) }
    }

    var ajusteDeTamanho: some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .named("atelie"))
            .onChanged { valor in modelo.ajustarTamanho(na: valor.location.y, layout: layout) }
    }
}
