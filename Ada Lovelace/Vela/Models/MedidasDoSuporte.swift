import CoreGraphics

enum MedidasDoSuporte {
    static func escala(_ largura: CGFloat) -> CGFloat { largura / ArteVela.largura }
    static func altura(largura: CGFloat) -> CGFloat { PosicaoArte.suporte.height * escala(largura) }
    static func desvioX(largura: CGFloat) -> CGFloat { (PosicaoArte.suporte.midX - ArteVela.centroX) * escala(largura) }
    static func desvioY(largura: CGFloat) -> CGFloat { (PosicaoArte.suporte.midY - ArteVela.baseY) * escala(largura) }
}
