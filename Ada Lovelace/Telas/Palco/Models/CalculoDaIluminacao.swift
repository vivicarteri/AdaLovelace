import SwiftUI

enum CalculoDaIluminacao {
    static let alcanceNoComeco: CGFloat = 0.8
    static let alcanceNoFim: CGFloat = 0.46
    static let escuroNoComeco: Double = 0.52
    static let escuroNoFim: Double = 0.82
    static let calorPerto: Double = 0.16

    static func quadro(instante: Double, progresso: Double, tela: CGSize,
                       reduzirMovimento: Bool) -> (alcance: CGFloat, escuro: Double, calor: Double, lado: CGFloat) {
        let t = instante
        let p = CGFloat(min(1, max(0, progresso)))
        let tremor = reduzirMovimento ? 0 : CGFloat(sin(t * 7.3) * 0.5 + sin(t * 11.9) * 0.3 + sin(t * 2.1) * 0.2)
        let maior = max(tela.width, tela.height)
        let alcance = maior * (Self.alcanceNoComeco + (Self.alcanceNoFim - Self.alcanceNoComeco) * p)
            * (1 + 0.02 * tremor)
        let escuro = (Self.escuroNoComeco + (Self.escuroNoFim - Self.escuroNoComeco) * Double(p))
            * (1 - 0.04 * Double(tremor))
        let lado = maior * 3.2
        return (alcance, escuro, calorPerto * (1 + 0.1 * Double(tremor)), lado)
    }
}
