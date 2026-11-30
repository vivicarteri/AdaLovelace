import SwiftUI

struct EnquadramentoDaFloresta {
    let quadro: Quadro
    let t: Double
    let sombra: Bool
    let camada: CamadaDaSombra?
    let reduzirMovimento: Bool

    var escala: CGFloat { Floresta.escala * quadro.escala }
    var opacidadeDaSombra: Double { camada?.opacidade ?? 0.7 }
    var tempoContinuo: Double {
        reduzirMovimento ? Floresta.instanteDoEclipse : RelogioDaHistoria.tempo(em: Date(timeIntervalSinceReferenceDate: t))
    }

    var relogio: Double {
        reduzirMovimento ? Floresta.instanteDoEclipse : Floresta.tempoDoCenario(tempoContinuo)
    }

    func larguraVisivel(tela: CGSize) -> CGFloat {
        tela.width / max(escala, 0.001)
    }

    func percurso(larguraVisivel: CGFloat) -> CGFloat {
        sombra ? larguraVisivel / max(camada?.escala ?? 1, 0.1) * 1.2 : larguraVisivel
    }

    func mostra(_ c: CamadaDaSombra?) -> Bool {
        guard sombra else { return true }
        guard let c else { return false }
        return camada == nil || camada == c
    }

    func faixa(larguraVisivel: CGFloat) -> (largura: CGFloat, painel: Int, fracao: Double, vizinhos: Int, centro: CGFloat) {
        let largura = Floresta.largura * escala
        let voltas = Floresta.desliza && !reduzirMovimento ? 2 * tempoContinuo / Floresta.periodoDosMovimentos : 0
        let painel = Int(floor(voltas))
        let fracao = voltas - Double(painel)
        let vizinhos = max(1, Int(ceil(larguraVisivel / Floresta.largura)))
        let centro = quadro.x(Floresta.noQuadro(x: Floresta.centroX))
        return (largura, painel, fracao, vizinhos, centro)
    }
}
