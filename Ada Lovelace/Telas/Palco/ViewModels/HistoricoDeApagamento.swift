import Foundation
import TipKit

enum HistoricoDeApagamento {
    static func registrar(_ jeito: JeitoDeApagar, movimentoLigado: Bool) {
        let padrao = UserDefaults.standard
        let mesmo = padrao.string(forKey: "ultimoJeitoDeApagar") == jeito.rawValue
        let vezes = mesmo ? padrao.integer(forKey: "vezesDoMesmoJeito") + 1 : 1
        padrao.set(jeito.rawValue, forKey: "ultimoJeitoDeApagar")
        padrao.set(vezes, forKey: "vezesDoMesmoJeito")

        let sugerido: JeitoDeApagar? = DicaOutroJeitoDeApagar.sugestao == 1 ? .toque
            : DicaOutroJeitoDeApagar.sugestao == 2 ? .virar : nil
        if sugerido == jeito {
            DicaOutroJeitoDeApagar().invalidate(reason: .actionPerformed)
            DicaOutroJeitoDeApagar.sugestao = 0
        } else if vezes >= 3 {
            switch jeito {
            case .toque:
                if movimentoLigado { DicaOutroJeitoDeApagar.sugestao = 2 }
            case .virar, .sopro:
                DicaOutroJeitoDeApagar.sugestao = 1
            }
        }
    }
}
