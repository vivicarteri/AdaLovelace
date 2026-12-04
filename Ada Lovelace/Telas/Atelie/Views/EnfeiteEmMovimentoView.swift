import SwiftUI
import TipKit

struct EnfeiteEmMovimentoView: View {
    let modelo: AtelieViewModel
    let g: LayoutAtelie

    var body: some View {
        if let arrastando = modelo.arrastando {
            EnfeiteView(tipo: arrastando.tipo,
                        lado: arrastando.ponto.x < g.centroX ? -1 : 1,
                        largura: g.larguraVela,
                        estilo: arrastando.estilo)
                .rotationEffect(.degrees(arrastando.giro))
                .opacity(arrastando.visivel ? 1 : 0)
                .position(x: arrastando.ponto.x,
                          y: arrastando.ponto.y
                             + MedidasDoEnfeite.alturaDoAlfinete(arrastando.tipo, estilo: arrastando.estilo, largura: g.larguraVela)
                             - MedidasDoEnfeite.alturaDesenho(arrastando.tipo, estilo: arrastando.estilo, largura: g.larguraVela) / 2)
                .allowsHitTesting(false)
        }
    }
}
