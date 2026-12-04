import SwiftUI
import TipKit

struct IluminacaoDoPalcoView: View {
    let g: LayoutPalco
    let acesa: Bool
    let topoCera: CGFloat
    let progresso: Double
    @AppStorage(Chaves.iluminacaoDramatica) private var iluminacaoDramatica = true

    @ViewBuilder
    var body: some View {
        Color.black.opacity(acesa ? MedidasDoPalco.escuroComVelaAcesa : MedidasDoPalco.escuroComVelaApagada)
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .animation(.easeInOut(duration: acesa ? 0.1 : 1.2), value: acesa)

        if acesa && iluminacaoDramatica {
            LuzDaVela(chama: CGPoint(x: g.centroX, y: topoCera - g.larguraVela * 0.7),
                      tela: g.tamanho, progresso: progresso)
                .transition(.opacity.animation(.easeOut(duration: 0.1)))
        }

        if acesa {
            RadialGradient(colors: [Color("dourado").opacity(0.55), .clear],
                           center: .center, startRadius: 4, endRadius: g.larguraVela * 4)
                .frame(width: g.larguraVela * 8, height: g.larguraVela * 8)
                .position(x: g.centroX, y: topoCera - g.larguraVela * 0.7)
                .allowsHitTesting(false)
                .transition(.opacity.animation(.easeOut(duration: 0.1)))
        }
    }
}
