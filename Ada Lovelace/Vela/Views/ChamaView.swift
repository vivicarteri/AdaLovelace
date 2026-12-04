import SwiftUI

struct ChamaView: View {
    var tamanho: CGFloat
    var movimento: Movimento? = nil
    var ancora: UnitPoint = .bottom
    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento

    var body: some View {
        TimelineView(.animation) { contexto in
            let t = contexto.date.timeIntervalSinceReferenceDate
            let imagem = AnimacaoDaChama.quadroDaChama(em: t, reduzirMovimento: reduzirMovimento)
            let f = AnimacaoDaChama.escala(em: t, reduzirMovimento: reduzirMovimento)
            let angulo = AnimacaoDaChama.angulo(em: t, base: movimento?.angulo ?? 0, reduzirMovimento: reduzirMovimento)

            ZStack(alignment: .bottom) {
                if arteExiste(imagem) {
                    Image(imagem)
                        .resizable()
                        .frame(width: tamanho * ArteVela.chamaLargura / ArteVela.chamaAltura, height: tamanho)
                } else {
                    Gota()
                        .fill(LinearGradient(colors: [Color("chamaClara"),
                                                      Color("chamaEscura")],
                                             startPoint: .top, endPoint: .bottom))
                        .frame(width: tamanho * 0.42, height: tamanho)
                    Gota()
                        .fill(Color("nucleoDaChama"))
                        .frame(width: tamanho * 0.2, height: tamanho * 0.45)
                        .padding(.bottom, tamanho * 0.04)
                }
            }
            .scaleEffect(x: 1 / sqrt(f), y: f, anchor: ancora)
            .rotationEffect(.radians(angulo), anchor: ancora)
        }
        .frame(width: tamanho, height: tamanho, alignment: .bottom)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

}

#Preview("ChamaView", traits: .sizeThatFitsLayout) {
    HStack(alignment: .bottom, spacing: 30) {
        ChamaView(tamanho: 40)
        ChamaView(tamanho: 80)
        ChamaView(tamanho: 140)
    }
    .padding(30)
    .background(Color("fundoEscuro"))
}
