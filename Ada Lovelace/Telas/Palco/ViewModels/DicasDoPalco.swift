import TipKit

extension PalcoViewModel {
    var podeSairDaCaixa: Bool {
        !sessao.foraDaCaixa && !trocando && (sessao.estado == .acesa || sessao.estado == .apagada)
    }

    var podeApagarNaCaixa: Bool {
        podeSairDaCaixa && sessao.estado == .acesa
    }

    var dicaAtual: (any Tip)? {
        guard !trocandoCena else { return nil }

        switch dicas.currentTip {
        case let dica as DicaRiscarOFosforo where controleFosforo.foraDaGaveta && !voiceOverLigado && !sessao.foraDaCaixa:
            return dica
        case let dica as DicaEntrarNaCaixa where sessao.foraDaCaixa && !voiceOverLigado:
            return dica
        case let dica as DicaSairDaCaixa where podeSairDaCaixa && !voiceOverLigado:
            return dica
        case let dica as DicaOutroJeitoDeApagar where podeApagarNaCaixa:
            return dica
        default:
            return nil
        }
    }
}
