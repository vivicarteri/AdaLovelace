import SwiftUI

extension Floresta {
    struct Estrela {
        let nome: String
        let altura: CGFloat
        let fase: Double
        let pontos: [Ponto]
    }

    static let estrelas: [Estrela] = estrelasDoRoteiro + estrelasDoCoracao

    static let lugaresDasEstrelasDoCoracao: [(f: CGFloat, y: CGFloat, nome: String, altura: CGFloat)] = [
        (0.36, 470, "florestaEstrela2", 96), (0.64, 430, "florestaEstrela1", 100),
        (0.15, 520, "florestaEstrela1", 92), (0.85, 480, "florestaEstrela2", 96)
    ]
    private static var estrelasDoCoracao: [Estrela] {
        let parou = agenda.coracao + descidaDoCoracao
        let vaiSubir = parou + coracaoParado
        let chegam = parou + descidaDaEstrela, saem = vaiSubir - 5 - descidaDaEstrela
        return lugaresDasEstrelasDoCoracao.enumerated().map { i, l in
            let atraso = Double(i % 2) * 6
            return Estrela(nome: l.nome, altura: l.altura, fase: 0.8 + Double(i) * 1.3, pontos: [
                Ponto(chegam + atraso, l.f, l.y), Ponto((chegam + saem) / 2, l.f, l.y + 30),
                Ponto(saem - atraso, l.f, l.y)])
        }
    }

    private static let estrelasDoRoteiro: [Estrela] = [
        Estrela(nome: "florestaEstrela1", altura: 150, fase: 0, pontos: [
            Ponto(30, 0.42, 140), Ponto(40, 0.42, 250), Ponto(60, 0.42, 456), Ponto(90, 0.42, 328),
            Ponto(140, 0.45, 160)]),
        Estrela(nome: "florestaEstrela1", altura: 150, fase: 1.1, pontos: [
            Ponto(240, 0.57, 243), Ponto(260, 0.57, 595), Ponto(290, 0.57, 850), Ponto(310, 0.57, 580),
            Ponto(350, 0.57, 110)]),
        Estrela(nome: "florestaEstrela2", altura: 104, fase: 2.3, pontos: [
            Ponto(30, 0.84, 80), Ponto(60, 0.84, 273), Ponto(90, 0.85, 480), Ponto(180, 0.88, 1120),
            Ponto(210, 0.9, 1330), Ponto(390, 0.9, 1200), Ponto(420, 0.89, 850), Ponto(480, 0.87, 638),
            Ponto(510, 0.86, 443), Ponto(560, 0.85, 400), Ponto(575, 0.84, 40)]),
        Estrela(nome: "florestaEstrela2", altura: 100, fase: 3.7, pontos: [
            Ponto(60, 0.21, 152), Ponto(90, 0.21, 420), Ponto(120, 0.23, 577), Ponto(180, 0.26, 1000),
            Ponto(210, 0.26, 1240), Ponto(360, 0.26, 1300), Ponto(450, 0.23, 720), Ponto(480, 0.23, 547),
            Ponto(510, 0.21, 290), Ponto(560, 0.21, 290), Ponto(575, 0.21, 40)]),
        Estrela(nome: "florestaEstrela1", altura: 96, fase: 4.4, pontos: [
            Ponto(150, 0.5, 430), Ponto(240, 0.52, 1063), Ponto(330, 0.52, 900), Ponto(345, 0.5, 700)]),
        Estrela(nome: "florestaEstrela2", altura: 92, fase: 5.2, pontos: [
            Ponto(150, 0.81, 152), Ponto(360, 0.8, 150), Ponto(400, 0.8, 60)]),
        Estrela(nome: "florestaEstrela1", altura: 90, fase: 0.6, pontos: [
            Ponto(180, 0.14, 182), Ponto(360, 0.15, 456), Ponto(420, 0.14, 91), Ponto(430, 0.14, 40)])
    ]

    static let descidaDaEstrela: Double = 20

    static func caminho(da e: Estrela, minimoY: CGFloat, foraY: CGFloat) -> [Ponto] {
        guard let primeiro = e.pontos.first, let ultimo = e.pontos.last else { return [] }
        let meio = e.pontos.map { Ponto($0.t, $0.f, max($0.y, minimoY)) }
        return [Ponto(primeiro.t - descidaDaEstrela, primeiro.f, foraY)] + meio
            + [Ponto(ultimo.t + descidaDaEstrela, ultimo.f, foraY)]
    }

}
