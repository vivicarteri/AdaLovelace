import SwiftUI

struct Projecao {
    static let escalaAlta = (x: CGFloat(1.08), y: CGFloat(1.08))
    static let escalaBaixa = (x: CGFloat(1.22), y: CGFloat(1.42))
    static let folgaDaCortina: CGFloat = 28

    let ancora: UnitPoint
    let escalaX: CGFloat
    let escalaY: CGFloat
    let descida: CGFloat

    @MainActor
    init(posicao: Double, progresso: Double, caixa: MedidasCaixa, tela: CGSize) {
        let cheia = GeometriaVela.alturaCheia(posicao: posicao, alturaMaxima: ArteVela.alturaMaxima)
        let altura = min(1, max(0, cheia * CGFloat(1 - progresso) / ArteVela.alturaMaxima))

        let chamaNaArte = ArteVela.baseY - ArteVela.alturaMaxima * altura
            + GeometriaVela.centroDaChama(largura: ArteVela.largura).y
        let fracaoNoPalco = min(1, max(0, chamaNaArte / Quadro.altura))
        let topoDaAbertura = caixa.centroDaAbertura.y - caixa.miniatura.height / 2
        let y = topoDaAbertura + fracaoNoPalco * caixa.miniatura.height
        let h = max(tela.height, 1)
        ancora = UnitPoint(x: caixa.centroDaAbertura.x / max(tela.width, 1), y: y / h)

        let baixa = 1 - altura
        escalaX = Projecao.escalaAlta.x + (Projecao.escalaBaixa.x - Projecao.escalaAlta.x) * baixa
        escalaY = Projecao.escalaAlta.y + (Projecao.escalaBaixa.y - Projecao.escalaAlta.y) * baixa

        let limite = (MedidasBambinela.fim(largura: tela.width, altura: h) + Projecao.folgaDaCortina) / h

        let a = ancora.y
        let topo = CamadaDaSombra.topoDoCeu
        descida = max(0, a - topo - (a - limite) / escalaY) * h
    }

    func linhaDasEstrelas(_ camada: CamadaDaSombra, altura h: CGFloat, margemSuperior: CGFloat) -> CGFloat {
        let naParede = margemSuperior + MedidasBarraDoPalco.linhaDasEstrelas
        let chama = ancora.y * h
        let antesDaLuz = chama + (naParede - chama) / max(escalaY, 0.01) - descida
        let chao = camada.ancoraY * h
        return chao + (antesDaLuz - chao) / max(camada.escala, 0.01)
    }
}
