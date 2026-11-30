import SwiftUI

enum PosicaoArte {
    private static func r(_ x0: CGFloat, _ y0: CGFloat, _ x1: CGFloat, _ y1: CGFloat) -> CGRect {
        CGRect(x: x0, y: y0, width: x1 - x0, height: y1 - y0)
    }
    static let suporte = r(ArteVela.noQuadroX(814), ArteVela.noQuadroY(1893),
                           ArteVela.noQuadroX(2218), ArteVela.noQuadroY(2286))
}

enum ArteVela {
    static let k: CGFloat = 0.87
    private static let meioDoRecorte: CGFloat = 1504
    private static let bordaDoPrato: CGFloat = 2067
    private static let topoDoRecorte: CGFloat = 458

    static func noQuadroX(_ x: CGFloat) -> CGFloat { centroX + (x - meioDoRecorte) * k }
    static func noQuadroY(_ y: CGFloat) -> CGFloat { baseY + (y - bordaDoPrato) * k }

    static let largura: CGFloat = 230
    static let larguraDesenho: CGFloat = 300 * k
    static let centroX: CGFloat = 634
    static let corpoTopo: CGFloat = 1083
    static let topoBaixo: CGFloat = corpoTopo + 312 * k
    static let corpoBaixo: CGFloat = corpoTopo + 1744 * k
    static let ceraAltura: CGFloat = 760 * k
    static let ceraLargura: CGFloat = 420 * k
    static let escondido: CGFloat = (2202 - bordaDoPrato) * k
    static let baseY: CGFloat = 2542
    static let alturaMaxima: CGFloat = 1459
    static let chamaDentro: CGFloat = (510 - topoDoRecorte) * k
    static let chamaLargura: CGFloat = 238 * k
    static let chamaAltura: CGFloat = 376 * k
    static let chamaDesvioX: CGFloat = (1486 - meioDoRecorte) * k
    private static let pavioX: CGFloat = (1477.5 - meioDoRecorte) * k
    private static let pontaDoPavioY: CGFloat = (473 - topoDoRecorte) * k
    static let ancoraDaChama = UnitPoint(x: 0.5 + (pavioX - chamaDesvioX) / chamaAltura,
                                         y: 1 - (chamaDentro - pontaDoPavioY) / chamaAltura)
    static let pavio: CGFloat = (503 - topoDoRecorte) * k
}

