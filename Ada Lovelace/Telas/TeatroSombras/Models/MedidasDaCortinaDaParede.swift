import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

enum MedidasBambinela {
    static let nome = "bambinela"
    static let alturaPadrao: CGFloat = 0.14
    static let alturaMaxima: CGFloat = 0.22
    static let fimDasFranjas: CGFloat = 437.0 / 476.0

    static let proporcao: CGFloat? = {
        #if canImport(UIKit)
        if let tamanho = UIImage(named: nome)?.size, tamanho.height > 0 { return tamanho.width / tamanho.height }
        #endif
        return nil
    }()

    static func altura(largura w: CGFloat, altura h: CGFloat) -> CGFloat {
        guard let proporcao else { return 0 }
        return min(max(h * alturaPadrao, w / proporcao), h * alturaMaxima)
    }

    static func fim(largura w: CGFloat, altura h: CGFloat) -> CGFloat {
        let faixa = altura(largura: w, altura: h)
        guard let proporcao else { return 0 }
        let alturaDaArte = max(faixa, w / proporcao)
        let cortada = (alturaDaArte - faixa) / 2
        return min(faixa, alturaDaArte * fimDasFranjas - cortada)
    }
}
