import SwiftUI

struct SuporteView: View {
    var largura: CGFloat

    var body: some View {
        let s = MedidasDoSuporte.escala(largura)
        Arte("velaSuporte") {
            VStack {
                Capsule().fill(Color("papel")).overlay(Capsule().stroke(Color("tinta"), lineWidth: 2))
                    .frame(width: largura * 1.9, height: 16)
                Spacer()
            }
        }
        .frame(width: PosicaoArte.suporte.width * s, height: PosicaoArte.suporte.height * s)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

#Preview("SuporteView", traits: .sizeThatFitsLayout) {
    SuporteView(largura: 80)
        .padding(30)
        .background(Color("fundoEscuro"))
}
