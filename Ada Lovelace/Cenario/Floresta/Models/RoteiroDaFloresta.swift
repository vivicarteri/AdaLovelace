import SwiftUI

extension Floresta {

    struct Andante {
        let peca: PecaAnimada
        let altura: CGFloat
        var pontos: [Ponto]
        var balanco: CGFloat = 0
        var fase: Double = 0

        var astro = false
        var aumento: CGFloat = 1.1
        var alturaNaTela: CGFloat { astro ? altura : altura * aumento }
        var largura: CGFloat { alturaNaTela * peca.peca.width / peca.peca.height }

        func comecando(em inicio: Double) -> Andante {
            guard let primeiro = pontos.first else { return self }
            var copia = self
            copia.pontos = pontos.map { Ponto($0.t + inicio - primeiro.t, $0.f, $0.y) }
            return copia
        }

        func achatado(_ fator: CGFloat) -> Andante {
            guard let primeiro = pontos.first else { return self }
            var copia = self
            copia.pontos = pontos.map { Ponto($0.t, $0.f, primeiro.y + ($0.y - primeiro.y) * fator) }
            return copia
        }
    }

    static let instanteDoEclipse: Double = 292

    static func topoLivre(no quadro: Quadro) -> CGFloat {
        let escalaNaTela = escala * quadro.escala
        let fimDaBarra = MedidasBarraDoPalco.margemSuperior + MedidasBarraDoPalco.diametro
        return max(altura * topoDasSombras, (fimDaBarra + 8 - quadro.origem.y) / max(escalaNaTela, 0.001))
    }

    static func astros(no quadro: Quadro) -> (sol: Andante, lua: Andante) {
        let topo = topoLivre(no: quadro)
        let balanco: CGFloat = 8
        let alturaRef: CGFloat = 770, centroRef: CGFloat = 742
        let limite = topoDaChamaPadrao - 20
        let cabe = max(200, limite - topo - 2 * balanco)
        let alturaDaLua = min(alturaRef, cabe), alturaDoSol = alturaDaLua
        let y = max(topo + balanco + alturaDaLua / 2, min(centroRef, limite - balanco - alturaDaLua / 2))
        let e = instanteDoEclipse
        let lua = [Ponto(0, foraEsquerda, y), Ponto(60, 0.0, y), Ponto(120, 0.12, y), Ponto(180, 0.24, y),
                   Ponto(240, 0.37, y), Ponto(e, 0.465, y), Ponto(360, 0.67, y), Ponto(420, 0.83, y),
                   Ponto(480, 0.99, y), Ponto(560, foraDireita, y)]
        let sol = [Ponto(0, foraDireita, y), Ponto(60, 1.01, y), Ponto(120, 0.89, y), Ponto(180, 0.77, y),
                   Ponto(240, 0.64, y), Ponto(e, 0.545, y), Ponto(360, 0.34, y), Ponto(420, 0.17, y),
                   Ponto(480, -0.02, y), Ponto(560, foraEsquerda, y)]
        var s = Andante(peca: CenarioNovo.sol, altura: alturaDoSol, pontos: sol, balanco: balanco, fase: 1.3)
        var l = Andante(peca: CenarioNovo.lua, altura: alturaDaLua, pontos: lua, balanco: balanco)
        s.astro = true
        l.astro = true
        return (s, l)
    }

    private static let nuvensDoAnimatic: [Andante] = [
        Andante(peca: CenarioNovo.nuvem1, altura: 144, pontos: [
            Ponto(100, foraEsquerda, 1110), Ponto(120, 0.04, 1110), Ponto(160, 0.28, 1100),
            Ponto(180, 0.5, 1110), Ponto(200, 0.77, 1110), Ponto(230, 0.91, 1080), Ponto(250, 0.97, 1110),
            Ponto(262, foraDireita, 1110)],
                balanco: 4, fase: 2.5, aumento: 2.0),
        Andante(peca: CenarioNovo.nuvem2, altura: 136, pontos: [
            Ponto(150, foraDireita, 360), Ponto(170, 0.94, 352), Ponto(190, 0.87, 395), Ponto(200, 0.76, 365),
            Ponto(220, 0.64, 480), Ponto(240, 0.42, 456), Ponto(260, 0.26, 577), Ponto(280, 0.16, 626),
            Ponto(300, 0.02, 638), Ponto(320, foraEsquerda, 600)],
                balanco: 5, fase: 1.1)
    ]

    private static let passarinhosDoAnimatic: [Andante] = [
        Andante(peca: CenarioNovo.passarinho, altura: 214, pontos: [
            Ponto(0, foraEsquerda, 273), Ponto(10, 0.01, 365), Ponto(20, 0.06, 425), Ponto(30, 0.14, 717),
            Ponto(40, 0.22, 850), Ponto(50, 0.27, 990), Ponto(60, 0.33, 1063), Ponto(80, 0.38, 1000),
            Ponto(100, 0.46, 1063), Ponto(120, 0.57, 970), Ponto(140, 0.67, 760), Ponto(160, 0.84, 500),
            Ponto(180, 0.99, 425), Ponto(195, foraDireita, 365)],
                balanco: 4, fase: 0.7, aumento: 1.85),
        Andante(peca: CenarioNovo.passarinho2, altura: 202, pontos: [
            Ponto(250, foraDireita, 425), Ponto(270, 0.94, 413), Ponto(280, 0.89, 535), Ponto(290, 0.79, 626),
            Ponto(300, 0.71, 760), Ponto(310, 0.63, 970), Ponto(320, 0.52, 1124), Ponto(330, 0.49, 1209),
            Ponto(340, 0.47, 1100), Ponto(350, 0.44, 1027), Ponto(360, 0.41, 1124), Ponto(380, 0.31, 1020),
            Ponto(400, 0.17, 1233), Ponto(410, 0.06, 1264), Ponto(420, 0.06, 1124), Ponto(430, -0.03, 1030),
            Ponto(440, foraEsquerda, 547)],
                balanco: 4, fase: 2.1, aumento: 1.85)
    ]

    struct Agenda {
        let nuvemBaixa: Double, passaroIda: Double, coelhoIda: Double, nuvemAlta: Double
        let coracao: Double
        let coelhoVolta: Double, passaroVolta: Double
        let fim: Double
    }

    static let agendaIPhone = Agenda(
        nuvemBaixa: -30,
        passaroIda: 55,
        coelhoIda: 192,
        nuvemAlta: 370,
        coracao: 545,
        coelhoVolta: 515,
        passaroVolta: 581,
        fim: 738)

    static let agendaIPad = Agenda(
        nuvemBaixa: 28,
        passaroIda: 88,
        coelhoIda: 203,
        nuvemAlta: 328,
        coracao: 554,
        coelhoVolta: 575,
        passaroVolta: 612,
        fim: 804)

    static let agenda: Agenda = noIPhone ? agendaIPhone : agendaIPad

    static let descidaDoCeu: CGFloat = 0.4

    static let nuvens: [Andante] = [
        nuvensDoAnimatic[0].comecando(em: agenda.nuvemBaixa).achatado(descidaDoCeu),
        nuvensDoAnimatic[1].comecando(em: agenda.nuvemAlta).achatado(descidaDoCeu)
    ]
    static let passarinhos: [Andante] = [
        passarinhosDoAnimatic[1].comecando(em: agenda.passaroIda).achatado(descidaDoCeu),
        passarinhosDoAnimatic[0].comecando(em: agenda.passaroVolta).achatado(descidaDoCeu)
    ]

    static let periodoDosMovimentos: Double = 600

    static func tempoDoCenario(_ tempo: Double) -> Double {
        tempo.truncatingRemainder(dividingBy: RelogioDaHistoria.ciclo)
    }

    static var topoDaChamaPadrao: CGFloat {
        let cheia = GeometriaVela.alturaCheia(posicao: VelaConfig().posicaoSlider, alturaMaxima: ArteVela.alturaMaxima)
        let pavio = ArteVela.baseY - cheia
        return (pavio - (ArteVela.chamaAltura - ArteVela.chamaDentro)) / escala
    }

}
