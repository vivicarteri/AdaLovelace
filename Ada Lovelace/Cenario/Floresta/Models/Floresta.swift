import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

enum Floresta {
    static let largura: CGFloat = 2732
    static let altura: CGFloat = 2048

    static let centroX: CGFloat = 1366

    static let escala: CGFloat = Quadro.altura / altura

    static let aumentoDosElementos: CGFloat = 1.1

    static var noIPhone: Bool {
        #if canImport(UIKit)
        UIDevice.current.userInterfaceIdiom == .phone
        #else
        false
        #endif
    }

    static var desliza: Bool { noIPhone }

    static func noQuadro(x: CGFloat) -> CGFloat { Quadro.largura / 2 + (x - centroX) * escala }
    static func noQuadro(y: CGFloat) -> CGFloat { y * escala }

    static let topoDasSombras: CGFloat = 0.12

    struct Peca {
        let nome: String
        let x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat
        var tinta: Color = .white
        var espelho = false
        var sombra: CamadaDaSombra? = nil
    }


    static let fundo = Peca(nome: "florestaFundo", x: 0, y: 0, w: 2732, h: 2048)

    static let arvores: [Peca] = [
        Peca(nome: "florestaFundoArvores2", x: 42, y: 660, w: 2522, h: 1381,
             tinta: Color("arvoresDoFundo"), sombra: .arvoresDeTras),
        Peca(nome: "florestaFundoArvores1", x: 42, y: 408, w: 2655, h: 1598,
             sombra: .arvoresDaFrente)
    ]

    static let arbustos: [Peca] = [
        Peca(nome: "florestaArbusto1", x: 0, y: 1426, w: 1158, h: 622, tinta: Color("arbustoEscuro"), sombra: .arbustos),
        Peca(nome: "florestaArbusto1", x: 1574, y: 1426, w: 1158, h: 622, tinta: Color("arbustoEscuro"), espelho: true,
             sombra: .arbustos),
        Peca(nome: "florestaArbusto2", x: 474, y: 1691, w: 1144, h: 357, espelho: true, sombra: .arbustos),
        Peca(nome: "florestaArbusto2", x: 1114, y: 1691, w: 1144, h: 357, sombra: .arbustos)
    ]

    static func onda(_ n: Double, _ tempo: Double, fase: Double = 0) -> Double {
        sin(2 * .pi * n * tempo / periodoDosMovimentos + fase)
    }
}
