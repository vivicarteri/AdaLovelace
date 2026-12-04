import SwiftUI

extension Floresta {
    static let descidaDoCoracao: Double = 28
    static let coracaoParado: Double = 131
    static let subidaDoCoracao: Double = 33
    static var duracaoDoCoracao: Double { descidaDoCoracao + coracaoParado + subidaDoCoracao }
    struct PassagemDoCoracao {
        let pontos: [(t: Double, y: CGFloat)]
        let chega: Double
        let sai: Double
        var inicio: Double { pontos.first?.t ?? 0 }
        var fim: Double { pontos.last?.t ?? 0 }
    }

    struct Coracao {
        let nome = "florestaCoracao"
        let w: CGFloat = 720, h: CGFloat = 566
        var fora: CGFloat { -h / 2 - 40 }
        var passagens: [PassagemDoCoracao] {
            let s = Floresta.agenda.coracao
            let parou = s + Floresta.descidaDoCoracao
            let vaiSubir = parou + Floresta.coracaoParado
            return [PassagemDoCoracao(pontos: [(s, fora), (parou, 840), (vaiSubir, 840),
                                               (vaiSubir + Floresta.subidaDoCoracao, fora)],
                                      chega: parou + 0.3, sai: vaiSubir - 0.5)]
        }
    }
    static let coracao = Coracao()
    static let meioDoCorpoDoCoracao: CGFloat = 0.552

    static func limiteDoCoracao() -> CGFloat {
        topoDaChamaPadrao - 20 - coracao.h / 2
    }

    static func passagemDoCoracao(_ relogio: Double) -> PassagemDoCoracao? {
        coracao.passagens.first(where: { relogio >= $0.inicio && relogio <= $0.fim })
    }

    static func yDoCoracao(_ p: PassagemDoCoracao, _ relogio: Double) -> CGFloat {
        let pts = p.pontos.map { (t: $0.t, y: min($0.y, limiteDoCoracao())) }
        guard let primeiro = pts.first, let ultimo = pts.last else { return coracao.fora }
        if relogio <= primeiro.t { return primeiro.y }
        if relogio >= ultimo.t { return ultimo.y }
        let j = pts.firstIndex(where: { $0.t > relogio }) ?? pts.count - 1
        let a = pts[j - 1], b = pts[j]
        let k = CGFloat((relogio - a.t) / max(b.t - a.t, 0.001))
        return a.y + (b.y - a.y) * k * k * (3 - 2 * k)
    }

}

extension Floresta {
    static func nomeDoCoracao(_ relogio: Double, passagem p: Floresta.PassagemDoCoracao) -> String {
        let c = Floresta.coracao
        let fps = ArteAnimada.fpsPadrao
        let entrada = ArteAnimada.quadros("florestaCoracaoEntrada")
        let saida = ArteAnimada.quadros("florestaCoracaoSaida")
        guard entrada > 0, saida > 0, arteExiste("florestaCoracaoSemFitas") else { return c.nome }
        let inicioDaSaida = p.sai - Double(saida) / fps
        if relogio < p.chega || relogio >= p.sai { return "florestaCoracaoSemFitas" }
        if relogio < p.chega + Double(entrada) / fps {
            return "florestaCoracaoEntrada_\(min(entrada, Int((relogio - p.chega) * fps) + 1))"
        }
        if relogio >= inicioDaSaida {
            return "florestaCoracaoSaida_\(min(saida, Int((relogio - inicioDaSaida) * fps) + 1))"
        }
        return c.nome
    }
}
