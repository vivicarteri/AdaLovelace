import SwiftUI

struct GotasDeCeraView: View {
    let escorridos: [Escorrido]
    let escala: CGFloat
    let fim: CGFloat

    var body: some View {
        TimelineView(.animation) { contexto in
            Canvas { gc, _ in
                gc.scaleBy(x: escala, y: escala)
                for escorrido in escorridos {
                    DesenhoDaGota(fim: fim).desenhar(escorrido, agora: contexto.date, em: &gc)
                }
            }
        }
        .frame(height: (fim + 120) * escala)
        .allowsHitTesting(false)
    }
}
