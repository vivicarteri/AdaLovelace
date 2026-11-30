import SwiftUI

struct FlorestaView: View {
    let quadro: Quadro
    let t: Double
    var sombra = false
    var acesa = true
    var camada: CamadaDaSombra? = nil
    var linhaDeCima: CGFloat? = nil

    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento

    var body: some View {
        let enquadramento = EnquadramentoDaFloresta(quadro: quadro, t: t, sombra: sombra,
                                                  camada: camada, reduzirMovimento: reduzirMovimento)
        GeometryReader { geo in
            let largura = enquadramento.larguraVisivel(tela: geo.size)
            let percurso = enquadramento.percurso(larguraVisivel: largura)
            ZStack {
                TerrenoDaFlorestaView(enquadramento: enquadramento, percurso: percurso)
                if enquadramento.mostra(.ceu) {
                    CeuDaFlorestaView(enquadramento: enquadramento, larguraVisivel: largura,
                                      percurso: percurso, linhaDeCima: linhaDeCima)
                }
                if enquadramento.mostra(.arbustos) {
                    TerrenoDaFlorestaView(enquadramento: enquadramento, percurso: percurso, mostrarArbustos: true)
                }
                if enquadramento.mostra(.ceu) {
                    AnimaisDaFlorestaView(enquadramento: enquadramento, larguraVisivel: largura, percurso: percurso)
                }
            }
        }
        .opacity(acesa || sombra ? 1 : 0)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

#Preview("Floresta: vela acesa") {
    GeometryReader { geo in
        TimelineView(.animation(minimumInterval: 1 / 30)) { contexto in
            FlorestaView(quadro: Quadro(tela: geo.size), t: contexto.date.timeIntervalSinceReferenceDate)
        }
    }
    .ignoresSafeArea()
    .background(Color("fundoEscuro"))
}

#Preview("Floresta: sombras") {
    GeometryReader { geo in
        TimelineView(.animation(minimumInterval: 1 / 30)) { contexto in
            FlorestaView(quadro: Quadro(tela: geo.size), t: contexto.date.timeIntervalSinceReferenceDate,
                         sombra: true)
                .opacity(0.7)
                .blur(radius: 2.5)
                .scaleEffect(1.15, anchor: .bottom)
        }
    }
    .ignoresSafeArea()
    .background(Color("papel"))
}
