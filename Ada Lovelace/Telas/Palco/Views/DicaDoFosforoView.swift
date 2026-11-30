import SwiftUI
import TipKit

struct DicaDoFosforoView: View {
    let dica: DicaRiscarOFosforo
    let g: LayoutPalco

    var body: some View {
        let margem: CGFloat = 16
        let largura = min(340, g.tamanho.width - margem * 2)

        let altoDoFosforo = g.repousoDoFosforo.y - (MedidasDoFosforo.tamanho * MedidasDoFosforo.proporcaoDaCabeca) - 8
        return VStack(spacing: 0) {
            Spacer(minLength: 0)
            HStack(spacing: 0) {
                Spacer(minLength: 0)
                TipView(dica)
                    .frame(width: largura)
            }
            .padding(.trailing, margem)
        }
        .frame(width: g.tamanho.width, height: max(0, altoDoFosforo))
        .position(x: g.tamanho.width / 2, y: max(0, altoDoFosforo) / 2)
        .transition(.opacity)
    }
}
