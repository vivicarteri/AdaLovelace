import SwiftUI
import Foundation

enum ArteAtelie {
    static let almofada1 = CGSize(width: 267, height: 231)
    static let almofada2 = CGSize(width: 408, height: 301)
    static let vaoEntreAlmofadas: CGFloat = 40
    static let alturaDosAlfinetes: CGFloat = 125
    static let meioDaCabeca: CGFloat = 22

    static let vagas: [(estilo: Int, almofada: Int, ponto: CGPoint, giro: Double)] = [
        (0, 0, CGPoint(x: 93, y: 40), -20),
        (0, 0, CGPoint(x: 174, y: 44), 22),
        (1, 1, CGPoint(x: 118, y: 92), -22),
        (2, 1, CGPoint(x: 184, y: 86), -6),
        (1, 1, CGPoint(x: 250, y: 86), 10),
        (2, 1, CGPoint(x: 314, y: 92), 26),
    ]

    static func estilos(daAlmofada almofada: Int) -> [Int] {
        var estilos: [Int] = []
        for vaga in vagas where vaga.almofada == almofada && !estilos.contains(vaga.estilo) {
            estilos.append(vaga.estilo)
        }
        return estilos
    }

    static let bandeja = CGSize(width: 925, height: 210)
    static let bandejaFrente = CGSize(width: 920, height: 78)
    static let frenteX: CGFloat = 3
    static let frenteY: CGFloat = 132
    static let fundoDasAlmofadasNaBandeja: CGFloat = 165
}

struct LayoutAtelie {
    let tamanho: CGSize
    var margemDeBaixo: CGFloat = 0
    var centroX: CGFloat { tamanho.width / 2 }
    var fundoDaTela: CGFloat { tamanho.height + margemDeBaixo }
    var baseY: CGFloat { tamanho.height * 0.68 }
    var alturaMaxima: CGFloat { larguraVela * ArteVela.alturaMaxima / ArteVela.largura }
    var larguraVela: CGFloat { min(tamanho.width * 0.17, tamanho.height * 0.48 * ArteVela.largura / ArteVela.alturaMaxima) }
    var caixinhaY: CGFloat { tamanho.height * 0.78 }
    var apoioDasAlmofadas: CGFloat { tamanho.height - 24 }

    func alturaCheia(_ posicao: Double) -> CGFloat {
        GeometriaVela.alturaCheia(posicao: posicao, alturaMaxima: alturaMaxima)
    }

    var pavio: CGFloat { larguraVela * ArteVela.pavio / ArteVela.largura }

    func topoDaCera(_ posicao: Double) -> CGFloat {
        baseY - alturaCheia(posicao) + pavio
    }
}

extension LayoutAtelie {
    static func meioDaParteVisivel(_ enfeite: Enfeite, meio: CGPoint, alturaCheia: CGFloat,
                                           largura: CGFloat) -> CGFloat {
        guard enfeite.tipo == .alfinete else { return meio.x }
        let tamanho = MedidasDoEnfeite.tamanho(.alfinete, estilo: enfeite.desenho, largura: largura)
        let borda = GeometriaVela.bordaDaCera(lado: enfeite.lado, altura: CGFloat(enfeite.altura) * alturaCheia,
                                         largura: largura, alturaCera: alturaCheia)
        let pontaDeFora = enfeite.lado < 0 ? meio.x - tamanho.width / 2 : meio.x + tamanho.width / 2
        return (pontaDeFora + borda) / 2
    }
}
