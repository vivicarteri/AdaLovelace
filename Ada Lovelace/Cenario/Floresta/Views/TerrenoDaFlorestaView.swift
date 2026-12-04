import SwiftUI

struct TerrenoDaFlorestaView: View {
    let enquadramento: EnquadramentoDaFloresta
    let percurso: CGFloat
    var mostrarArbustos = false

    private var quadro: Quadro { enquadramento.quadro }
    private var sombra: Bool { enquadramento.sombra }
    private var escala: CGFloat { enquadramento.escala }
    private var opacidadeDaSombra: Double { enquadramento.opacidadeDaSombra }

    var body: some View {
        if mostrarArbustos { arbustos(percurso) } else { mataAoFundo(percurso) }
    }

    private func mataAoFundo(_ percurso: CGFloat) -> some View {
        faixa(larguraVisivel: percurso) {
            if !sombra { peca(Floresta.fundo) }
            ForEach(Floresta.arvores.indices, id: \.self) { indice in
                let arvore = Floresta.arvores[indice]
                if enquadramento.mostra(arvore.sombra) { peca(arvore) }
            }
        }
    }

    private func arbustos(_ percurso: CGFloat) -> some View {
        faixa(larguraVisivel: percurso) {
            ForEach(Floresta.arbustos.indices, id: \.self) { indice in
                peca(Floresta.arbustos[indice])
            }
        }
    }

    private func faixa<Conteudo: View>(larguraVisivel: CGFloat,
                                       alternaEspelho: Bool = true,
                                       @ViewBuilder conteudo: () -> Conteudo) -> some View {
        let (largura, painel, fracao, vizinhos, centro) = enquadramento.faixa(larguraVisivel: larguraVisivel)
        let painelDeArte = ZStack { conteudo() }
        return ZStack {
            ForEach(-vizinhos...vizinhos, id: \.self) { i in
                painelDeArte
                    .frame(width: largura, height: Floresta.altura * escala)
                    .clipped()
                    .scaleEffect(x: alternaEspelho && !(painel + i).isMultiple(of: 2) ? -1 : 1, y: 1)
                    .position(x: centro + (CGFloat(i) - fracao) * largura,
                              y: quadro.y(Quadro.altura / 2))
            }
        }
    }

    private func peca(_ p: Floresta.Peca) -> some View {
        let fundo = p.nome == Floresta.fundo.nome
        let vista = Image(p.nome)
            .resizable()
            .frame(width: p.w * Floresta.escala * quadro.escala, height: p.h * Floresta.escala * quadro.escala)
            .scaleEffect(x: p.espelho ? -1 : 1, y: 1)
            .colorMultiply(sombra ? .black : p.tinta)
        return PapelDaFloresta(enquadramento: enquadramento).comSombraDePapel(vista, altura: p.h, ativa: !fundo)
            .opacity(sombra ? opacidadeDaSombra : 1)
            .position(x: (p.x + p.w / 2) * escala, y: (p.y + p.h / 2) * escala)
    }
}
