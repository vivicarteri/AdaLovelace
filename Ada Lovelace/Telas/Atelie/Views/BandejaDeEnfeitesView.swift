import SwiftUI
import TipKit

struct BandejaDeEnfeitesView: View {
    let modelo: AtelieViewModel
    let g: LayoutAtelie

    var body: some View {
        AlmofadasDeAlfinetesView(modelo: modelo, g: g)
            .position(x: g.centroX, y: g.caixinhaY)
    }

}
