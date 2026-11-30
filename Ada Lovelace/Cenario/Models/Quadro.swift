import SwiftUI

struct Quadro {
    static let largura: CGFloat = 1290
    static let altura: CGFloat = 2796

    let escala: CGFloat
    let origem: CGPoint

    init(tela: CGSize, deslocamento: CGPoint = .zero) {
        escala = min(tela.width / Quadro.largura, tela.height / Quadro.altura)
        origem = CGPoint(x: (tela.width - Quadro.largura * escala) / 2 + deslocamento.x,
                         y: (tela.height - Quadro.altura * escala) / 2 + deslocamento.y)
    }

    init(geo: GeometryProxy) {
        let i = geo.safeAreaInsets
        self.init(tela: CGSize(width: geo.size.width + i.leading + i.trailing,
                               height: geo.size.height + i.top + i.bottom),
                  deslocamento: CGPoint(x: -i.leading, y: -i.top))
    }

    func x(_ v: CGFloat) -> CGFloat { origem.x + v * escala }
    func y(_ v: CGFloat) -> CGFloat { origem.y + v * escala }
}

