import SwiftUI

extension Floresta {
    struct Parada {
        let t: Double
        let f: CGFloat
        init(_ t: Double, _ f: CGFloat) { self.t = t; self.f = f }
    }

    private static let coelhoIda: [Parada] = [
        Parada(0, foraEsquerda), Parada(10, 0.12), Parada(20, 0.34), Parada(70, 0.46), Parada(80, 0.61),
        Parada(130, 0.72), Parada(140, 0.94), Parada(190, foraDireita)]
    private static let coelhoVolta: [Parada] = [
        Parada(300, foraDireita), Parada(310, 0.98), Parada(360, 0.92), Parada(370, 0.78), Parada(380, 0.62),
        Parada(420, 0.57), Parada(430, 0.42), Parada(440, 0.29), Parada(490, 0.14), Parada(500, foraEsquerda)]

    static let caminhosDoCoelho: [[Parada]] = [
        comecando(coelhoIda, em: agenda.coelhoIda),
        comecando(coelhoVolta, em: agenda.coelhoVolta)
    ]

    private static func comecando(_ paradas: [Parada], em inicio: Double) -> [Parada] {
        guard let primeira = paradas.first else { return paradas }
        return paradas.map { Parada($0.t + inicio - primeira.t, $0.f) }
    }

    static let ritmoDoCoelhoSentado: [Int] = [
        1, 1, 2, 3, 3, 4, 5, 5, 6, 7, 7, 8, 9, 9, 10, 11, 11, 12, 13, 13, 14, 15, 15, 16, 17, 17, 18, 19, 19,
        20, 21, 21, 22, 23, 23, 24, 25, 25, 26, 27, 27, 28, 29, 29, 30, 31, 31, 32, 33, 33, 34, 35, 35, 36, 37,
        37, 38, 39, 39, 40, 41, 41, 41, 42, 42, 42, 41, 41, 41, 42, 42, 42, 41, 41, 41, 42, 42, 42, 41, 41, 41,
        43, 43]
    static let inicioDaRespiracao = 60
    static let fimDaRespiracao = 81
    static let ritmoDoPulo: [Int] = [
        1, 2, 2, 3, 4, 4, 5, 6, 6, 7, 8, 8, 9, 10, 10, 11, 12, 12, 13, 14, 14, 15, 16, 16, 17, 18, 18, 19,
        20, 20, 21, 22, 22, 23, 24, 24, 25]
    static let progressoDoPulo: [CGFloat] = [
        0.048, 0.076, 0.076, 0.145, 0.168, 0.168, 0.216, 0.261, 0.261, 0.333, 0.397, 0.397, 0.545, 0.595,
        0.595, 0.688, 0.73, 0.73, 0.798, 0.858, 0.858, 0.913, 0.948, 0.948, 0.974, 1, 1, 1, 1, 1, 1, 1, 1,
        1, 1, 1, 1]
    static let velocidadeDoPulo: Double = 1.2
    static let misturaDoPulo: Double = 0.5
    static var duracaoDoPulo: Double { Double(ritmoDoPulo.count) / (12 * velocidadeDoPulo) }
    static let coelhoW: CGFloat = 740, coelhoH: CGFloat = 647
    static let pesDoCoelho: CGFloat = 1950
    static let subidaDaSombraDoCoelho: CGFloat = 260
    static let pesNoQuadro: CGFloat = 863 / 910

    static let duracaoDaVirada = Double(inicioDaRespiracao) / 12
    static let duracaoDaPreparacao = Double(ritmoDoCoelhoSentado.count - fimDaRespiracao) / 12
    static let paradoDepoisDaVirada: Double = 5
    static let viradasPorParada = 4

    static func viradasAutomaticas(sentado: Double) -> [Double] {
        guard sentado >= duracaoDaVirada + duracaoDaPreparacao else { return [] }
        let n = max(1, min(viradasPorParada, Int(sentado / (duracaoDaVirada + paradoDepoisDaVirada))))
        let folga = (sentado - Double(n) * duracaoDaVirada) / Double(n)
        return (0..<n).map { Double($0) * (duracaoDaVirada + folga) }
    }

    static func viradaAgora(desde s: Double, sentado: Double) -> Double? {
        viradasAutomaticas(sentado: sentado).last { s >= $0 && s < $0 + duracaoDaVirada }
    }

    static func quadroSentado(desde s: Double, faltam r: Double) -> Int {
        if r <= duracaoDaPreparacao {
            let i = min(ritmoDoCoelhoSentado.count - 1, fimDaRespiracao + Int((duracaoDaPreparacao - r) * 12))
            return ritmoDoCoelhoSentado[max(fimDaRespiracao, i)]
        }
        if let inicio = viradaAgora(desde: s, sentado: s + r) {
            return ritmoDoCoelhoSentado[min(inicioDaRespiracao - 1, max(0, Int((s - inicio) * 12)))]
        }
        let ciclo = fimDaRespiracao - inicioDaRespiracao
        return ritmoDoCoelhoSentado[inicioDaRespiracao + max(0, Int(s * 12)) % ciclo]
    }

    static func inicioDoPulo(_ paradas: [Parada], _ k: Int) -> Double {
        k + 1 < paradas.count ? max(paradas[k].t, paradas[k + 1].t - duracaoDoPulo) : paradas[k].t
    }

    static var velocidadeDoChao: CGFloat { desliza ? 2 * largura / CGFloat(periodoDosMovimentos) : 0 }

    static let posesDoPulo: [(quadro: Int, instante: Double, andou: CGFloat)] = {
        var poses: [(quadro: Int, instante: Double, andou: CGFloat)] = []
        for (i, q) in ritmoDoPulo.enumerated() where poses.last?.quadro != q {
            poses.append((q, Double(i) / 12, progressoDoPulo[i]))
        }
        return poses
    }()

    static let puloMinimo: CGFloat = 250

    static func coelho(_ t: Double, larguraVisivel: CGFloat)
        -> (dx: CGFloat, quadro: String, proximo: String?, mistura: CGFloat, paraDireita: Bool)? {
        let tamanho = coelhoW * 0.5
        for paradas in caminhosDoCoelho {
            guard let primeira = paradas.first, let ultima = paradas.last,
                  t >= primeira.t, t < ultima.t else { continue }
            let v = velocidadeDoChao
            func lugar(_ p: Parada) -> CGFloat { distanciaDoMeio(p.f, larguraVisivel: larguraVisivel, tamanho: tamanho) }
            func comecaPulo(_ k: Int) -> Double { inicioDoPulo(paradas, k) }
            func noRoteiro(_ k: Int, _ t: Double) -> CGFloat {
                let meio = (paradas[k].t + comecaPulo(k)) / 2
                return lugar(paradas[k]) - v * CGFloat(t - meio)
            }
            var desvio = [CGFloat](repeating: 0, count: paradas.count)
            if v > 0 {
                var soma: CGFloat = 0
                for k in 1..<paradas.count {
                    if k >= 2 && k < paradas.count - 1 {
                        let de = noRoteiro(k - 1, comecaPulo(k - 1)) + desvio[k - 1]
                        let ate = noRoteiro(k, paradas[k].t) + soma
                        let lado: CGFloat = paradas[k].f > paradas[k - 1].f ? 1 : -1
                        let falta = lado * puloMinimo - (ate - de)
                        if falta * lado > 0 { soma += falta }
                    }
                    desvio[k] = soma
                }
            }
            func sentado(_ k: Int, _ t: Double) -> CGFloat { noRoteiro(k, t) + desvio[k] }
            for k in 0..<(paradas.count - 1) {
                let a = paradas[k], b = paradas[k + 1]
                guard t >= a.t, t < b.t else { continue }
                let paraDireita = b.f > a.f
                let pulo = comecaPulo(k)
                if t < pulo {
                    let q = quadroSentado(desde: t - a.t, faltam: pulo - t)
                    return (sentado(k, t), "florestaCoelho_\(q)", nil, 0, paraDireita)
                }
                let poses = posesDoPulo
                let agora = (t - pulo) * velocidadeDoPulo
                let i = max(0, (poses.lastIndex(where: { $0.instante <= agora }) ?? 0))
                let j = min(i + 1, poses.count - 1)
                let intervalo = poses[j].instante - poses[i].instante
                let fracao: Double = intervalo > 0 ? min(1, max(0, (agora - poses[i].instante) / intervalo)) : 0
                let andou = poses[i].andou + (poses[j].andou - poses[i].andou) * CGFloat(fracao)
                let inicioDaMistura = 1 - misturaDoPulo
                let u = min(1, max(0, (fracao - inicioDaMistura) / max(misturaDoPulo, 0.001)))
                let m = CGFloat(u * u * (3 - 2 * u))
                let de = sentado(k, pulo), ate = sentado(k + 1, b.t)
                return (de + (ate - de) * andou, "florestaCoelhoPulo_\(poses[i].quadro)",
                        j != i ? "florestaCoelhoPulo_\(poses[j].quadro)" : nil, m, paraDireita)
            }
        }
        return nil
    }

}
