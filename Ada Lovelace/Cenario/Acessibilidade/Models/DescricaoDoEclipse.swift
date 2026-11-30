import SwiftUI

extension CenaAoVivo {
    private static let encostando: CGFloat = 1.0
    private static let quaseCompleto: CGFloat = 0.6
    private static let eclipse: CGFloat = 0.3
    private static let prestes: Double = 30
    private static let acabouDeFormar: Double = 40
    private static func distancia(_ astros: (sol: Floresta.Andante, lua: Floresta.Andante), _ t: Double,
                                  _ c: Contexto) -> CGFloat? {
        guard let s = posicao(astros.sol, t, c), let l = posicao(astros.lua, t, c) else { return nil }
        return abs(s.dx - l.dx) / max(astros.sol.largura, 1)
    }

    private static func meioDoEclipse(_ astros: (sol: Floresta.Andante, lua: Floresta.Andante),
                                      _ c: Contexto) -> (t: Double, d: CGFloat) {
        var melhor = (t: Floresta.instanteDoEclipse, d: CGFloat.greatestFiniteMagnitude)
        for t in stride(from: Floresta.instanteDoEclipse - 60, through: Floresta.instanteDoEclipse + 60, by: 1) {
            if let d = distancia(astros, t, c), d < melhor.d { melhor = (t, d) }
        }
        return melhor
    }

    static func solELua(_ c: Contexto) -> (frase: String, x: CGFloat) {
        let astros = Floresta.astros(no: c.quadro)
        let w = astros.sol.largura
        let sol = posicao(astros.sol, c.relogio, c).flatMap { c.naTela($0.dx, w) ? $0 : nil }
        let lua = posicao(astros.lua, c.relogio, c).flatMap { c.naTela($0.dx, w) ? $0 : nil }
        let meio = meioDoEclipse(astros, c)
        let depois = c.relogio > meio.t
        if c.reduzirMovimento, let s = sol, let l = lua {
            return ("Agora é o eclipse: a lua está na frente do sol.", c.noAlvo((s.dx + l.dx) / 2))
        }

        switch (sol, lua) {
        case (nil, nil):
            return (depois ? "Agora o sol e a lua já foram embora." : "Agora o sol e a lua ainda não apareceram.", 0.5)
        case (let s?, nil):
            return (depois ? "Agora a lua já saiu; o sol está saindo pela \(lado(s.dx))."
                           : "Agora o sol está entrando pela \(lado(s.dx)); a lua ainda não apareceu.", c.noAlvo(s.dx))
        case (nil, let l?):
            return (depois ? "Agora o sol já saiu; a lua está saindo pela \(lado(l.dx))."
                           : "Agora a lua está entrando pela \(lado(l.dx)); o sol ainda não apareceu.", c.noAlvo(l.dx))
        case (let s?, let l?):
            let x = c.noAlvo((s.dx + l.dx) / 2)
            let d = abs(s.dx - l.dx) / max(w, 1)
            let naBeira = c.naBeira(s.dx, w) || c.naBeira(l.dx, w)
            let eclipseCompleto = d <= max(eclipse, meio.d + 0.05)
            if eclipseCompleto { return ("Agora é o eclipse: a lua está na frente do sol.", x) }
            if !depois {
                if d <= quaseCompleto { return ("Agora a lua já cobre boa parte do sol: o eclipse está quase completo.", x) }
                if d <= encostando { return ("Agora estão formando o eclipse: a lua começa a passar na frente do sol.", x) }
                let vaiEncostar = (distancia(astros, c.relogio + prestes, c) ?? .greatestFiniteMagnitude) <= encostando
                if vaiEncostar { return ("Agora estão prestes a formar o eclipse.", x) }
                if naBeira {
                    return ("Agora o sol está entrando pela \(lado(s.dx)) e a lua pela \(lado(l.dx)).", x)
                }
                return ("Agora o sol, à \(lado(s.dx)), e a lua, à \(lado(l.dx)), vêm devagar um na direção do outro.", x)
            }
            if c.relogio - meio.t <= acabouDeFormar {
                return ("Agora acabaram de formar o eclipse e estão se separando.", x)
            }
            if naBeira {
                return ("Agora o sol está saindo pela \(lado(s.dx)) e a lua pela \(lado(l.dx)).", x)
            }
            return ("Agora já se cruzaram: o sol vai para a \(lado(s.dx)) e a lua para a \(lado(l.dx)).", x)
        }
    }
}
