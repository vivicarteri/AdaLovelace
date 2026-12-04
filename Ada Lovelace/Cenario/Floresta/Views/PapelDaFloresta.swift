import SwiftUI

struct PapelDaFloresta {
    let enquadramento: EnquadramentoDaFloresta

    var quadro: Quadro { enquadramento.quadro }
    var sombra: Bool { enquadramento.sombra }
    var escala: CGFloat { enquadramento.escala }
    var opacidadeDaSombra: Double { enquadramento.opacidadeDaSombra }
    var tempoContinuo: Double { enquadramento.tempoContinuo }
    var reduzirMovimento: Bool { enquadramento.reduzirMovimento }
    var t: Double { enquadramento.t }

    static var recorteDosLados: some View { Rectangle().padding(.vertical, -4000) }

    static let sombraDoPapel = (opacidade: 0.62, raio: CGFloat(0.024), x: CGFloat(0.008), y: CGFloat(0.024),
                                raioMinimo: CGFloat(6))

    func comSombraDePapel<V: View>(_ vista: V, altura: CGFloat, ativa: Bool = true) -> some View {
        let s = Self.sombraDoPapel
        let raio = max(s.raioMinimo, altura * s.raio)
        let passo = raio / s.raio
        return vista
            .compositingGroup()
            .shadow(color: .black.opacity(sombra || !ativa ? 0 : s.opacidade),
                    radius: raio * escala, x: passo * s.x * escala, y: passo * s.y * escala)
            .compositingGroup()
    }

    @ViewBuilder
    func andante(_ a: Floresta.Andante, _ relogio: Double, _ larguraVisivel: CGFloat,
                         _ percurso: CGFloat) -> some View {
        if let p = Floresta.posicao(a.pontos, relogio, larguraVisivel: larguraVisivel, tamanho: a.largura) {
            let caminho = a.astro ? Floresta.caminhoDoAstro(p.dx, larguraVisivel: larguraVisivel, tamanho: a.largura) : p.dx
            let dx = Floresta.esticar(caminho, larguraVisivel: larguraVisivel,
                                      percurso: sombra ? percurso : nil, tamanho: a.largura)
            let balanco = reduzirMovimento ? 0 : a.balanco * CGFloat(Floresta.onda(57, tempoContinuo, fase: a.fase * 4))
            let vista = comSombraDePapel(
                PecaAnimadaView(peca: a.peca, t: t, fase: a.fase)
                    .frame(width: a.largura * escala, height: a.alturaNaTela * escala)
                    .modifier(TomDaSombraDoCeu(ativo: sombra)),
                altura: a.alturaNaTela)
                .opacity(sombra ? opacidadeDaSombra : 1)
                .position(x: quadro.x(Floresta.noQuadro(x: Floresta.centroX + dx)),
                          y: quadro.y(Floresta.noQuadro(y: p.y + balanco)))
            if sombra { vista } else { vista.mask(Self.recorteDosLados) }
        }
    }
}
