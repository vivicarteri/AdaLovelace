import SwiftUI

struct AnimaisDaFlorestaView: View {
    let enquadramento: EnquadramentoDaFloresta

    var quadro: Quadro { enquadramento.quadro }
    var sombra: Bool { enquadramento.sombra }
    var escala: CGFloat { enquadramento.escala }
    var opacidadeDaSombra: Double { enquadramento.opacidadeDaSombra }
    var tempoContinuo: Double { enquadramento.tempoContinuo }
    var reduzirMovimento: Bool { enquadramento.reduzirMovimento }
    var t: Double { enquadramento.t }

    let larguraVisivel: CGFloat
    let percurso: CGFloat

    private var papel: PapelDaFloresta { PapelDaFloresta(enquadramento: enquadramento) }

    var body: some View {
        animais(enquadramento.relogio, larguraVisivel, percurso)
    }

    private func animais(_ relogio: Double, _ larguraVisivel: CGFloat, _ percurso: CGFloat) -> some View {
        Group {
            coelho(relogio, larguraVisivel, percurso)
            ForEach(Floresta.passarinhos.indices, id: \.self) { indice in
                papel.andante(Floresta.passarinhos[indice], relogio, larguraVisivel, percurso)
            }
        }
    }

    @ViewBuilder
    private func coelho(_ relogio: Double, _ larguraVisivel: CGFloat, _ percurso: CGFloat) -> some View {
        if arteExiste("florestaCoelho_1"),
           let c = Floresta.coelho(relogio, larguraVisivel: larguraVisivel) {
            let w = Floresta.coelhoW, h = Floresta.coelhoH
            let dx = Floresta.esticar(c.dx, larguraVisivel: larguraVisivel,
                                      percurso: sombra ? percurso : nil, tamanho: w * 0.5)
            let centroY = Floresta.pesDoCoelho - (Floresta.pesNoQuadro - 0.5) * h
                - (sombra ? Floresta.subidaDaSombraDoCoelho : 0)
            let proxima = reduzirMovimento ? nil : c.proximo
            let desenho = ZStack {
                Image(reduzirMovimento ? "florestaCoelho_1" : c.quadro)
                    .resizable()
                    .opacity(proxima == nil ? 1 : Double(min(1, 2 * (1 - c.mistura))))
                if let proxima {
                    Image(proxima)
                        .resizable()
                        .opacity(Double(min(1, 2 * c.mistura)))
                }
            }
            let vista = papel.comSombraDePapel(desenho
                .frame(width: w * escala, height: h * escala)
                .scaleEffect(x: c.paraDireita ? 1 : -1, y: 1)
                .modifier(TomDaSombraDoCeu(ativo: sombra)),
                altura: h * 0.6)
                .opacity(sombra ? opacidadeDaSombra : 1)
                .position(x: quadro.x(Floresta.noQuadro(x: Floresta.centroX + dx)),
                          y: quadro.y(Floresta.noQuadro(y: centroY)))
            if sombra { vista } else { vista.mask(PapelDaFloresta.recorteDosLados) }
        }
    }
}
