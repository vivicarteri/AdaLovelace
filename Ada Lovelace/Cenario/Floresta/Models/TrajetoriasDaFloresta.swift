import SwiftUI

extension Floresta {
    struct Ponto {
        let t: Double
        let f: CGFloat
        let y: CGFloat
        init(_ t: Double, _ f: CGFloat, _ y: CGFloat) { self.t = t; self.f = f; self.y = y }
    }

    static let foraEsquerda: CGFloat = -1000
    static let foraDireita: CGFloat = 1000

    static func distanciaDoMeio(_ f: CGFloat, larguraVisivel: CGFloat, tamanho: CGFloat) -> CGFloat {
        let w = max(larguraVisivel, largura)
        if f <= foraEsquerda { return -(w + tamanho) / 2 - 20 }
        if f >= foraDireita { return (w + tamanho) / 2 + 20 }
        return (f - 0.5) * w
    }

    static func posicao(_ pontos: [Ponto], _ t: Double, larguraVisivel: CGFloat,
                        tamanho: CGFloat) -> (dx: CGFloat, y: CGFloat)? {
        guard let primeiro = pontos.first, let ultimo = pontos.last,
              t >= primeiro.t, t <= ultimo.t else { return nil }
        let i = max(0, (pontos.lastIndex(where: { $0.t <= t }) ?? 0))
        let j = min(i + 1, pontos.count - 1)
        func dx(_ k: Int) -> CGFloat {
            distanciaDoMeio(pontos[max(0, min(k, pontos.count - 1))].f, larguraVisivel: larguraVisivel, tamanho: tamanho)
        }
        func y(_ k: Int) -> CGFloat { pontos[max(0, min(k, pontos.count - 1))].y }
        let duracao = pontos[j].t - pontos[i].t
        let s = CGFloat(duracao > 0 ? (t - pontos[i].t) / duracao : 0)
        return (catmullRom(dx(i - 1), dx(i), dx(j), dx(j + 1), s),
                catmullRom(y(i - 1), y(i), y(j), y(j + 1), s))
    }

    static func catmullRom(_ p0: CGFloat, _ p1: CGFloat, _ p2: CGFloat, _ p3: CGFloat, _ s: CGFloat) -> CGFloat {
        let s2 = s * s, s3 = s2 * s
        return 0.5 * (2 * p1 + (p2 - p0) * s + (2 * p0 - 5 * p1 + 4 * p2 - p3) * s2 + (3 * p1 - p0 - 3 * p2 + p3) * s3)
    }

    static func caminhoDoAstro(_ dx: CGFloat, larguraVisivel: CGFloat, tamanho: CGFloat) -> CGFloat {
        guard larguraVisivel < largura * 0.9 else { return dx }
        let perto = largura * 0.12
        let foraDaFloresta = distanciaDoMeio(foraDireita, larguraVisivel: larguraVisivel, tamanho: tamanho)
        let foraDaTela = (larguraVisivel + tamanho) / 2 + 20
        guard abs(dx) > perto, foraDaTela > perto, foraDaFloresta > perto else { return dx }
        let k = (foraDaTela - perto) / (foraDaFloresta - perto)
        return (dx < 0 ? -1 : 1) * (perto + (abs(dx) - perto) * k)
    }

    static func esticar(_ dx: CGFloat, larguraVisivel: CGFloat, percurso: CGFloat?, tamanho: CGFloat) -> CGFloat {
        guard let percurso, percurso > larguraVisivel else { return dx }
        let meia = (larguraVisivel + tamanho) / 2
        let u = min(1.3, abs(dx) / max(meia, 1))
        let k = (percurso + tamanho) / (larguraVisivel + tamanho)
        return dx * (1 + (k - 1) * u * u)
    }

}
