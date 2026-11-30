import SwiftUI

enum MedidasBarraDoPalco {
    static let margemSuperior: CGFloat = 8
    static let diametro: CGFloat = 44

    static let folgaDasEstrelas: CGFloat = 16

    static var linhaDasEstrelas: CGFloat { margemSuperior + diametro + folgaDasEstrelas }
}

struct LayoutPalco {
    let tamanho: CGSize
    let quadro: Quadro

    let fundoDaTela: CGFloat

    init(geo: GeometryProxy) {
        tamanho = geo.size
        quadro = Quadro(geo: geo)
        fundoDaTela = geo.size.height + geo.safeAreaInsets.bottom
    }

    var centroX: CGFloat { quadro.x(ArteVela.centroX) }

    var baseY: CGFloat { fundoDaTela - (PosicaoArte.suporte.maxY - ArteVela.baseY) * quadro.escala }

    var topoDoPrato: CGFloat { baseY + (PosicaoArte.suporte.minY - ArteVela.baseY) * quadro.escala }
    var alturaMaxima: CGFloat { ArteVela.alturaMaxima * quadro.escala }
    var larguraVela: CGFloat { ArteVela.largura * quadro.escala }
    var larguraCaixa: CGFloat { min(tamanho.width * 0.34, 150) }
    var alturaCaixa: CGFloat { MedidasDaCaixaDeFosforos.altura(largura: larguraCaixa) }

    var caixa: CGPoint {
        CGPoint(x: tamanho.width - larguraCaixa * 0.34,
                y: botaoBaixoY + MedidasDaCaixaDeFosforos.meioDoDesenhoAcima(largura: larguraCaixa))
    }

    private static let respiroDosBotoesDeBaixo: CGFloat = 20

    var botaoBaixoX: CGFloat { tamanho.width * 0.17 }
    var botaoBaixoY: CGFloat {
        let normal = tamanho.height * 0.92
        let raio: CGFloat = 30

        let alcaComeca = quadro.x(PosicaoArte.suporte.minX)
        let alcaTermina = alcaComeca + PosicaoArte.suporte.width * quadro.escala * 0.26
        let encosta = botaoBaixoX + raio > alcaComeca && botaoBaixoX - raio < alcaTermina
        guard encosta else { return normal }
        let respiro = LayoutPalco.ehIPhone ? LayoutPalco.respiroDosBotoesDeBaixo : 0
        return min(normal, topoDoPrato - raio - 10 - respiro)
    }

    private static var ehIPhone: Bool {
        #if canImport(UIKit)
        UIDevice.current.userInterfaceIdiom == .phone
        #else
        false
        #endif
    }

    var lixa: CGRect {
        let faixa = MedidasDaCaixaDeFosforos.faixaDaLixa(largura: larguraCaixa)
        return faixa.offsetBy(dx: caixa.x - larguraCaixa / 2, dy: caixa.y - alturaCaixa / 2)
    }

    var repousoDoFosforo: CGPoint {
        let bordaEsquerda = caixa.x - larguraCaixa / 2
        let pe = CGPoint(x: bordaEsquerda - MedidasDaCaixaDeFosforos.corrida(largura: larguraCaixa) * 0.5,
                         y: caixa.y)
        let desvio = MedidasDoFosforo.peDesdeACabeca()
        return CGPoint(x: pe.x - desvio.width, y: pe.y - desvio.height)
    }

    var saidaDoFosforo: CGPoint {
        CGPoint(x: repousoDoFosforo.x, y: repousoDoFosforo.y + alturaCaixa * 0.35)
    }

    func pontaDoPavio(posicao: Double, progresso: Double) -> CGPoint {
        CGPoint(x: centroX, y: baseY - alturaCheia(posicao) * CGFloat(1 - progresso))
    }

    func alturaCheia(_ posicao: Double) -> CGFloat {
        GeometriaVela.alturaCheia(posicao: posicao, alturaMaxima: alturaMaxima)
    }
}

enum MedidasDoPalco {
    static let escuroComVelaApagada: Double = 0.58
    static let escuroComVelaAcesa: Double = 0.2
}

extension LayoutPalco {
    func alturaDaChamaNaTela(caixa: MedidasCaixa, margens: EdgeInsets, foraDaCaixa: Bool, posicao: Double, progresso: Double) -> Double {
        let y: CGFloat
        if foraDaCaixa {
            y = caixa.centroDaAbertura.y
        } else {
            let topoCera = baseY - alturaCheia(posicao) * CGFloat(1 - progresso)
            y = topoCera + GeometriaVela.centroDaChama(largura: larguraVela).y
        }
        let alturaDaTela = max(tamanho.height + margens.top + margens.bottom, 1)
        return min(1, max(0, Double(1 - (y + margens.top) / alturaDaTela)))
    }
}
