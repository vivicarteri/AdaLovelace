import SwiftUI

enum ParteDaCena {
    case estrelas, solELua, nuvens, passarinhos, coracao, coelho
}

@MainActor
enum CenaAoVivo {
    static func agora(_ parte: ParteDaCena, _ data: Date, tela: CGSize, reduzirMovimento: Bool)
        -> (frase: String, x: CGFloat, largura: CGFloat) {
        let c = Contexto(data: data, tela: tela, reduzirMovimento: reduzirMovimento)
        let parada = reduzirMovimento && parte != .coelho ? " A cena está parada." : ""
        switch parte {
        case .estrelas:
            return (estrelas(c) + parada, 0.5, 0.7)
        case .solELua:
            let r = solELua(c)
            return (r.frase + parada, r.x, 0.3)
        case .nuvens:
            let r = nuvens(c)
            return (r.frase + parada, r.x, 0.25)
        case .passarinhos:
            let r = passarinhos(c)
            return (r.frase + parada, r.x, 0.2)
        case .coracao:
            return (coracao(c) + parada, 0.5, 0.25)
        case .coelho:
            let r = coelho(c)
            return (r.frase, r.x, 0.16)
        }
    }

    struct Contexto {
        let relogio: Double
        let larguraVisivel: CGFloat
        let quadro: Quadro
        let reduzirMovimento: Bool

        init(data: Date, tela: CGSize, reduzirMovimento: Bool) {
            self.reduzirMovimento = reduzirMovimento
            relogio = reduzirMovimento ? Floresta.instanteDoEclipse
                                       : Floresta.tempoDoCenario(RelogioDaHistoria.tempo(em: data))
            quadro = Quadro(tela: tela)
            larguraVisivel = tela.width / max(Floresta.escala * quadro.escala, 0.001)
        }

        func fracao(_ dx: CGFloat) -> CGFloat { 0.5 + dx / max(larguraVisivel, 1) }
        func noAlvo(_ dx: CGFloat) -> CGFloat { min(0.9, max(0.1, fracao(dx))) }
        func naTela(_ dx: CGFloat, _ w: CGFloat) -> Bool { abs(dx) - w / 2 < larguraVisivel / 2 }
        func naBeira(_ dx: CGFloat, _ w: CGFloat) -> Bool { naTela(dx, w) && abs(dx) + w / 2 > larguraVisivel / 2 }
    }

    static func posicao(_ a: Floresta.Andante, _ t: Double, _ c: Contexto) -> (dx: CGFloat, y: CGFloat)? {
        guard let p = Floresta.posicao(a.pontos, t, larguraVisivel: c.larguraVisivel, tamanho: a.largura) else { return nil }
        return (a.astro ? Floresta.caminhoDoAstro(p.dx, larguraVisivel: c.larguraVisivel, tamanho: a.largura) : p.dx, p.y)
    }

    static func lado(_ dx: CGFloat) -> String { dx < 0 ? "esquerda" : "direita" }

    private static let numeros = ["nenhuma", "uma", "duas", "três", "quatro", "cinco", "seis", "sete",
                                  "oito", "nove", "dez"]
    static func numero(_ n: Int) -> String { n < numeros.count ? numeros[n] : "\(n)" }

    private static func estrelas(_ c: Contexto) -> String {
        let escala = Floresta.escala * c.quadro.escala
        let topoDaTela = -c.quadro.origem.y / max(escala, 0.001)
        var noCeu = 0, chegando = 0, indo = 0
        for e in Floresta.estrelas {
            let tamanho = e.altura * Floresta.aumentoDosElementos
            let minimoY = Floresta.topoLivre(no: c.quadro) + tamanho * 1.06 / 2 + 10
            let foraY = min((-c.quadro.origem.y - 80) / max(escala, 0.001), 0) - tamanho
            guard let p = Floresta.posicao(Floresta.caminho(da: e, minimoY: minimoY, foraY: foraY), c.relogio,
                                           larguraVisivel: c.larguraVisivel, tamanho: tamanho),
                  c.naTela(p.dx, tamanho), p.y + tamanho / 2 > topoDaTela
            else { continue }
            noCeu += 1
            if let primeiro = e.pontos.first, c.relogio < primeiro.t { chegando += 1 }
            if let ultimo = e.pontos.last, c.relogio > ultimo.t { indo += 1 }
        }
        guard noCeu > 0 else { return "Agora não há estrelas no céu." }
        var frase = noCeu == 1 ? "Agora há uma estrela no céu" : "Agora há \(numero(noCeu)) estrelas no céu"
        if noCeu == 1 {
            if chegando == 1 { frase += ", chegando" }
            if indo == 1 { frase += ", indo embora" }
        } else {
            if chegando > 0 { frase += ", \(numero(chegando)) delas chegando" }
            if indo > 0 { frase += ", \(numero(indo)) indo embora" }
        }
        return frase + "."
    }

    private static func coracao(_ c: Contexto) -> String {
        guard let p = Floresta.passagemDoCoracao(c.relogio) else { return "Agora ele não está na cena." }
        let fps = ArteAnimada.fpsPadrao
        let abrir = Double(ArteAnimada.quadros("florestaCoracaoEntrada")) / fps
        let fechar = Double(ArteAnimada.quadros("florestaCoracaoSaida")) / fps
        let r = c.relogio
        if r < p.chega { return "Agora ele está descendo do alto." }
        if r < p.chega + abrir { return "Agora ele está parado em cima da vela, abrindo as fitas." }
        if r < p.sai - fechar { return "Agora ele está parado em cima da vela, com as fitas abertas." }
        if r < p.sai { return "Agora ele está fechando as fitas." }
        return "Agora ele está subindo e indo embora pelo alto."
    }

    private static func coelho(_ c: Contexto) -> (frase: String, x: CGFloat) {
        let foraDaCena = c.reduzirMovimento ? "Agora ele não está na cena." : "Agora ele não está na cena, logo volta."
        guard let coelho = Floresta.coelho(c.relogio, larguraVisivel: c.larguraVisivel) else {
            return (foraDaCena, c.relogio < Floresta.agenda.coracao ? 0.9 : 0.1)
        }
        let fracao = c.fracao(coelho.dx)
        guard fracao > 0, fracao < 1 else { return (foraDaCena, fracao < 0.5 ? 0.1 : 0.9) }
        let frase: String
        if c.reduzirMovimento {
            frase = "Agora ele está sentado, parado."
        } else if coelho.quadro.hasPrefix("florestaCoelhoPulo") {
            frase = "Agora ele está pulando."
        } else {
            frase = "Agora ele está sentado."
        }
        return (frase, min(0.9, max(0.1, fracao)))
    }
}
