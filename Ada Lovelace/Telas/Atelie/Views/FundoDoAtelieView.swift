import SwiftUI
import TipKit

struct FundoDoAtelieView: View {

    var body: some View {
        ZStack {
            Color("fundoEscuro").ignoresSafeArea()
            CortinaLateralView(fechada: true)
            Color.black.opacity(MedidasDoPalco.escuroComVelaApagada)
                .ignoresSafeArea()
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
