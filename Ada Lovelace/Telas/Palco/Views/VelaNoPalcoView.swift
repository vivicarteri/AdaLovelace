import SwiftUI
import TipKit

struct VelaNoPalcoView: View {
    let modelo: PalcoViewModel
    @EnvironmentObject private var sessao: SessaoVela
    let g: LayoutPalco
    let acesa: Bool
    let alturaCheia: CGFloat
    let espacoChama: CGFloat

    var body: some View {
        ZStack {
            VelaView(alturaCheia: alturaCheia,
                     largura: g.larguraVela,
                     progresso: sessao.progresso,
                     acesa: acesa,
                     destaque: acesa,
                     apagouEm: modelo.fumacaDoFim ?? modelo.fumacaDaTroca ?? sessao.apagouEm,
                     fumacaCurta: modelo.fumacaDoFim != nil,
                     movimento: sessao.movimento,
                     enfeites: sessao.config.enfeites,
                     caidos: sessao.caidos,
                     quedaComFisica: true)
                .accessibilityHidden(true)
                .position(x: g.centroX,
                          y: g.baseY - (alturaCheia + espacoChama) / 2 + (modelo.afundando ? alturaCheia + espacoChama : 0))
        }
        .frame(width: g.tamanho.width, height: g.tamanho.height)
        .mask(alignment: .top) { Rectangle().frame(height: g.baseY + 2) }
        .opacity(modelo.velaNovaVisivel ? 1 : 0)
    }
}
