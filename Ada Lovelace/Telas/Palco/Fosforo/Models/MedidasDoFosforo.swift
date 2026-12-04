import SwiftUI

enum MedidasDoFosforo {
    static let tamanho: CGFloat = 70
    static let inclinacao: Angle = .degrees(-30)
    static let proporcaoDaCabeca: CGFloat = 0.1
    static let pivo = UnitPoint(x: 0.5, y: proporcaoDaCabeca)
    static let desvioDoCentro = tamanho * (0.5 - proporcaoDaCabeca)
    static let arte = CGSize(width: 58, height: 324)

    static func peDesdeACabeca() -> CGSize {
        let comprimento = tamanho * 0.85
        let angulo = inclinacao.radians
        return CGSize(width: -comprimento * sin(angulo), height: comprimento * cos(angulo))
    }

    static func pontaDaChama(cabeca: CGPoint) -> CGPoint {
        let distancia = tamanho * 0.32
        let angulo = inclinacao.radians
        return CGPoint(x: cabeca.x + distancia * sin(angulo), y: cabeca.y - distancia * cos(angulo))
    }
}

enum MedidasDaCaixaDeFosforos {
    static let emRepouso: CGFloat = 0.28
    private static let luva = CGSize(width: 562, height: 384)
    private static let larguraDaGavetaNaArte: CGFloat = 217
    private static let gavetaAbertaNaArte: CGFloat = -207
    private static let corridaNaArte: CGFloat = 184
    private static let desenhoDaLuva: ClosedRange<CGFloat> = 9...315

    static func altura(largura: CGFloat) -> CGFloat {
        largura * luva.height / luva.width
    }

    static func meioDoDesenhoAcima(largura: CGFloat) -> CGFloat {
        let meio = (desenhoDaLuva.lowerBound + desenhoDaLuva.upperBound) / 2
        return altura(largura: largura) * (0.5 - meio / luva.height)
    }

    static func corrida(largura: CGFloat) -> CGFloat {
        largura * corridaNaArte / luva.width
    }

    static func larguraDaGaveta(largura: CGFloat) -> CGFloat {
        larguraDaGavetaNaArte * (largura / luva.width)
    }

    static func desvioDaGaveta(largura: CGFloat, aberta: CGFloat) -> CGFloat {
        (gavetaAbertaNaArte + (1 - aberta) * corridaNaArte) * (largura / luva.width)
    }

    static func faixaDaLixa(largura: CGFloat) -> CGRect {
        let altura = altura(largura: largura)
        return CGRect(x: largura * 0.041, y: altura * 0.052, width: largura * 0.916, height: altura * 0.229)
    }
}
