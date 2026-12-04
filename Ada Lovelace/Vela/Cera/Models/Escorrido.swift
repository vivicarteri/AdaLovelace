import SwiftUI

struct Escorrido {
    let inicio: Date
    let x: CGFloat, y: CGFloat
    let largura: CGFloat
    let semente: Double
    let curva: CGFloat
    let inclinacao: CGFloat
    let onda: CGFloat
    let velocidade: CGFloat
    let comprimento: CGFloat

    static let formando = 2.2

    var fio: CGFloat { min(max(largura * 0.3, 6), 10.5, largura / 2 - 4) }

    func centro(_ yy: CGFloat) -> CGFloat {
        let d = max(0, yy - y)
        let k = min(1, d / 90)
        let s = k * k * (3 - 2 * k)
        let noCorpo = min(max(x, 128), 262)
        return x + (noCorpo - x) * s + (curva * CGFloat(sin(Double(d / onda) + semente)) + inclinacao * d) * s
    }

    private var comeco: CGFloat { y + 34 }

    private func duracao(fim: CGFloat) -> Double {
        Double(max(1, fim + 80 + comprimento - comeco) / velocidade)
    }

    func saindo(agora: Date) -> Bool {
        agora.timeIntervalSince(inicio) < Escorrido.formando + Double((comprimento + 60) / velocidade)
    }

    func saiu(fim: CGFloat) -> Bool {
        Date.now.timeIntervalSince(inicio) > Escorrido.formando + duracao(fim: fim)
    }

    func cabeca(agora: Date, fim: CGFloat) -> (CGFloat, CGFloat) {
        let t = agora.timeIntervalSince(inicio)
        if t < Escorrido.formando {
            let k = CGFloat(t / Escorrido.formando)
            let s = k * k * (3 - 2 * k)
            return (y - fio * 1.6 + (comeco - y + fio * 1.6) * s, fio)
        }
        let distancia = max(1, fim + 80 + comprimento - comeco)
        let u = min(1, (t - Escorrido.formando) / duracao(fim: fim))
        var p = 0.55 * u + 0.45 * (1 - (1 - u) * (1 - u))
        p += 0.012 * sin(u * .pi * 6 + semente) * u * (1 - u) * 4
        return (comeco + distancia * CGFloat(p), fio)
    }
}
