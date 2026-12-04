import SwiftUI

struct CeuDaFlorestaView: View {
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
    var linhaDeCima: CGFloat? = nil

    private var papel: PapelDaFloresta { PapelDaFloresta(enquadramento: enquadramento) }

    var body: some View {
        ceu(enquadramento.relogio, larguraVisivel, percurso)
    }

    private func ceu(_ relogio: Double, _ larguraVisivel: CGFloat, _ percurso: CGFloat) -> some View {
        let astros = Floresta.astros(no: quadro)
        return Group {
            estrelas(relogio, larguraVisivel, percurso)
            papel.andante(astros.sol, relogio, larguraVisivel, percurso)
            papel.andante(astros.lua, relogio, larguraVisivel, percurso)
            ForEach(Floresta.nuvens.indices, id: \.self) { indice in
                papel.andante(Floresta.nuvens[indice], relogio, larguraVisivel, percurso)
            }
            coracao(relogio)
        }
    }

    @ViewBuilder
    private func coracao(_ relogio: Double) -> some View {
        if let p = Floresta.passagemDoCoracao(relogio) {
            let c = Floresta.coracao
            let balanco = reduzirMovimento ? 0 : 6 * CGFloat(Floresta.onda(57, tempoContinuo, fase: 0.9))
            let y = Floresta.yDoCoracao(p, relogio) + balanco
            papel.comSombraDePapel(Image(Floresta.nomeDoCoracao(relogio, passagem: p))
                .resizable()
                .frame(width: c.w * escala, height: c.h * escala)
                .modifier(TomDaSombraDoCeu(ativo: sombra)),
                altura: c.h)
                .opacity(sombra ? opacidadeDaSombra : 1)
                .position(x: quadro.x(ArteVela.centroX) - (Floresta.meioDoCorpoDoCoracao - 0.5) * c.w * escala,
                          y: quadro.y(Floresta.noQuadro(y: y)))
        }
    }

    private func estrelas(_ relogio: Double, _ larguraVisivel: CGFloat, _ percurso: CGFloat) -> some View {
        ForEach(Floresta.estrelas.indices, id: \.self) { i in
            let e = Floresta.estrelas[i]
            let tamanho = e.altura * Floresta.aumentoDosElementos
            let abaixoDosBotoes = linhaDeCima.map { ($0 - quadro.origem.y) / max(escala, 0.001) } ?? 0
            let topo = max(Floresta.topoLivre(no: quadro), abaixoDosBotoes)
            let minimoY = topo + tamanho * 1.06 / 2 + 10
            let altoDaTela = (-quadro.origem.y - 80) / max(escala, 0.001)
            let foraY = min(altoDaTela, 0) - tamanho
            if let p = Floresta.posicao(Floresta.caminho(da: e, minimoY: minimoY, foraY: foraY), relogio,
                                        larguraVisivel: larguraVisivel, tamanho: tamanho) {
                let dx = Floresta.esticar(p.dx, larguraVisivel: larguraVisivel,
                                          percurso: sombra ? percurso : nil, tamanho: tamanho)
                let vista = estrela(e)
                    .position(x: quadro.x(Floresta.noQuadro(x: Floresta.centroX + dx)),
                              y: quadro.y(Floresta.noQuadro(y: p.y)))
                if sombra { vista } else { vista.mask(PapelDaFloresta.recorteDosLados) }
            }
        }
    }

    private func estrela(_ e: Floresta.Estrela) -> some View {
        let pulso = reduzirMovimento ? 0 : (1 + Floresta.onda(86, tempoContinuo, fase: e.fase)) / 2
        let tamanho = e.altura * Floresta.aumentoDosElementos * escala * (1 + 0.06 * pulso)
        let flutua = reduzirMovimento ? 0 : 8 * Floresta.onda(48, tempoContinuo, fase: e.fase)
        return papel.comSombraDePapel(Image(e.nome)
            .resizable()
            .scaledToFit()
            .frame(width: tamanho, height: tamanho)
            .modifier(TomDaSombraDoCeu(ativo: sombra)),
            altura: e.altura * Floresta.aumentoDosElementos)
            .opacity(sombra ? opacidadeDaSombra : 1)
            .offset(y: flutua * escala)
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
