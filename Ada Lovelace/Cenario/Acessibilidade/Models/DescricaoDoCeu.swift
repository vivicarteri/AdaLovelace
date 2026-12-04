import SwiftUI

extension CenaAoVivo {
    private static let olharAFrente: Double = 4
    private static let subidaMinima: CGFloat = 30

    private struct Passando {
        let dx: CGFloat
        let y: CGFloat
        let indoX: CGFloat
        let indoY: CGFloat
        let naBeira: Bool
    }

    private static func passando(_ a: Floresta.Andante, _ c: Contexto) -> Passando? {
        guard let p = posicao(a, c.relogio, c), c.naTela(p.dx, a.largura) else { return nil }
        let adiante = posicao(a, c.relogio + olharAFrente, c) ?? p
        let dentro = a.pontos.filter { $0.f > Floresta.foraEsquerda && $0.f < Floresta.foraDireita }
        let sentido = (dentro.last?.f ?? 1) - (dentro.first?.f ?? 0)
        let subida = adiante.y - p.y
        return Passando(dx: p.dx, y: p.y, indoX: sentido,
                        indoY: abs(subida) >= subidaMinima ? subida : 0,
                        naBeira: c.naBeira(p.dx, a.largura))
    }

    private static func caminho(_ p: Passando) -> String {
        let vaiPara = p.indoX < 0 ? "esquerda" : "direita"
        guard p.naBeira else { return "indo para a \(vaiPara)" }
        let paraFora = (p.dx < 0) == (p.indoX < 0)
        return paraFora ? "saindo pela \(lado(p.dx))" : "entrando pela \(lado(p.dx))"
    }

    static func nuvens(_ c: Contexto) -> (frase: String, x: CGFloat) {
        let astros = Floresta.astros(no: c.quadro)
        let sol = posicao(astros.sol, c.relogio, c)
        let lua = posicao(astros.lua, c.relogio, c)
        let vistas = Floresta.nuvens.compactMap { a in passando(a, c).map { (a, $0) } }
        guard !vistas.isEmpty else { return ("Agora não há nuvens no céu.", 0.5) }

        func descricao(_ a: Floresta.Andante, _ p: Passando) -> String {
            let altura = p.y < 800 ? "no alto" : "baixo, perto das árvores"
            func naFrente(_ astro: (dx: CGFloat, y: CGFloat)?) -> Bool {
                guard let astro else { return false }
                return abs(p.dx - astro.dx) < (a.largura + astros.sol.largura) / 2 * 0.8
                    && abs(p.y - astro.y) < (a.alturaNaTela + astros.sol.alturaNaTela) / 2 * 0.8
            }
            let frenteSol = naFrente(sol), frenteLua = naFrente(lua)
            let frente = frenteSol && frenteLua ? ", na frente do sol e da lua"
                : frenteSol ? ", na frente do sol" : frenteLua ? ", na frente da lua" : ""
            return "\(altura), \(caminho(p))\(frente)"
        }

        let x = c.noAlvo(vistas[0].1.dx)
        if vistas.count == 1 {
            return ("Agora uma nuvem passa \(descricao(vistas[0].0, vistas[0].1)).", x)
        }
        let partes = vistas.map { descricao($0.0, $0.1) }
        return ("Agora \(numero(vistas.count)) nuvens passam: uma \(partes[0]); outra \(partes.dropFirst().joined(separator: "; outra ")).", x)
    }

    static func passarinhos(_ c: Contexto) -> (frase: String, x: CGFloat) {
        let vistos = Floresta.passarinhos.compactMap { passando($0, c) }
        guard let primeiro = vistos.first else { return ("Agora não há passarinhos no céu.", 0.5) }

        func descricao(_ p: Passando) -> String {
            let deOnde = p.indoX < 0 ? "da direita para a esquerda" : "da esquerda para a direita"
            let altura = p.indoY > 0 ? ", descendo" : p.indoY < 0 ? ", subindo" : ""
            if p.naBeira { return "\(caminho(p))\(altura)" }
            return "\(deOnde)\(altura)"
        }

        let x = c.noAlvo(primeiro.dx)
        if vistos.count == 1 {
            let p = primeiro
            let verbo = p.naBeira ? "está" : "voa"
            return ("Agora um passarinho \(verbo) \(descricao(p)).", x)
        }
        return ("Agora \(numero(vistos.count)) passarinhos voam: \(vistos.map(descricao).joined(separator: "; ")).", x)
    }
}
