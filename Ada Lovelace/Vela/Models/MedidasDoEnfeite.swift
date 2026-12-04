import SwiftUI

enum MedidasDoEnfeite {
    private static let alfinetes: [(tamanho: CGSize, ponta: CGPoint, cabeca: ClosedRange<CGFloat>)] = [
        (CGSize(width: 143, height: 61), CGPoint(x: 135, y: 28.5), 6...54),
        (CGSize(width: 153, height: 59), CGPoint(x: 147, y: 15), 7...50),
        (CGSize(width: 140, height: 38), CGPoint(x: 133, y: 18.5), 6...31),
    ]

    static var usaArte: Bool { arteExiste("alfinete1") }

    static func desenhoDoAlfinete(_ estilo: Int) -> (tamanho: CGSize, ponta: CGPoint) {
        let m = medidas(estilo)
        return (m.tamanho, m.ponta)
    }
    private static func escala(_ largura: CGFloat) -> CGFloat { largura / ArteVela.largura * ArteVela.k }

    static func espessuraDaAgulha(largura: CGFloat) -> CGFloat {
        usaArte ? 4 * escala(largura) : 2
    }
    private static func medidas(_ estilo: Int) -> (tamanho: CGSize, ponta: CGPoint, cabeca: ClosedRange<CGFloat>) {
        alfinetes[((estilo % alfinetes.count) + alfinetes.count) % alfinetes.count]
    }

    static func tamanho(_ tipo: TipoEnfeite, estilo: Int = 0, largura: CGFloat) -> CGSize {
        let haste = largura * 0.55
        switch tipo {
        case .alfinete:
            guard usaArte else { return CGSize(width: haste + 10, height: 10) }
            let m = medidas(estilo).tamanho, f = escala(largura)
            return CGSize(width: m.width * f, height: m.height * f)
        case .penduricalho:
            return CGSize(width: haste * 0.7 + 7, height: largura * 0.35 + 23)
        }
    }

    static func ponta(_ tipo: TipoEnfeite, estilo: Int = 0, largura: CGFloat) -> CGPoint {
        let t = tamanho(tipo, estilo: estilo, largura: largura)
        switch tipo {
        case .alfinete:
            guard usaArte else { return CGPoint(x: t.width, y: 5) }
            let p = medidas(estilo).ponta, f = escala(largura)
            return CGPoint(x: p.x * f, y: p.y * f)
        case .penduricalho:
            return CGPoint(x: t.width, y: 3.5)
        }
    }

    static func enterrado(_ tipo: TipoEnfeite, estilo: Int = 0, largura: CGFloat) -> CGFloat {
        switch tipo {
        case .alfinete:
            return usaArte ? tamanho(tipo, estilo: estilo, largura: largura).width * 0.22 : largura * 0.55 * 0.3
        case .penduricalho:
            return largura * 0.55 * 0.7 * 0.3
        }
    }

    static func alturaDesenho(_ tipo: TipoEnfeite, estilo: Int = 0, largura: CGFloat) -> CGFloat {
        tamanho(tipo, estilo: estilo, largura: largura).height
    }

    static func alturaDoAlfinete(_ tipo: TipoEnfeite, estilo: Int = 0, largura: CGFloat) -> CGFloat {
        alturaDesenho(tipo, estilo: estilo, largura: largura) - ponta(tipo, estilo: estilo, largura: largura).y
    }

    static func acima(_ tipo: TipoEnfeite, estilo: Int = 0, largura: CGFloat) -> CGFloat {
        ponta(tipo, estilo: estilo, largura: largura).y
    }

    static func abaixo(_ tipo: TipoEnfeite, estilo: Int = 0, largura: CGFloat) -> CGFloat {
        alturaDoAlfinete(tipo, estilo: estilo, largura: largura)
    }

    static func ocupaAcima(_ tipo: TipoEnfeite, largura: CGFloat) -> CGFloat {
        guard tipo == .alfinete else { return 3.5 }
        guard usaArte else { return 5 }
        return (alfinetes.map { $0.ponta.y - $0.cabeca.lowerBound }.max() ?? 0) * escala(largura)
    }

    static func ocupaAbaixo(_ tipo: TipoEnfeite, largura: CGFloat) -> CGFloat {
        guard tipo == .alfinete else { return 3.5 }
        guard usaArte else { return 5 }
        return (alfinetes.map { $0.cabeca.upperBound - $0.ponta.y }.max() ?? 0) * escala(largura)
    }
}

extension TamanhoEnfeite {
    static func daVela(largura: CGFloat, alturaCheia: CGFloat) -> TamanhoEnfeite {
        let altura = max(alturaCheia, 1)
        func fracao(_ pontos: CGFloat) -> Double { Double(pontos / altura) }
        return TamanhoEnfeite(
            alfineteAcima: fracao(MedidasDoEnfeite.ocupaAcima(.alfinete, largura: largura)),
            alfineteAbaixo: fracao(MedidasDoEnfeite.ocupaAbaixo(.alfinete, largura: largura)),
            penduricalhoAcima: fracao(MedidasDoEnfeite.ocupaAcima(.penduricalho, largura: largura)),
            penduricalhoAbaixo: fracao(MedidasDoEnfeite.ocupaAbaixo(.penduricalho, largura: largura))
        )
    }
}
