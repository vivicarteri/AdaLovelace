import SwiftUI

struct TracadoDaFumaca {
    let motor: MotorDeFumaca
    let cor: Color

    func tracar(_ gc: GraphicsContext, larguraExtra: CGFloat, opacidade: Double) {
        let agora = motor.agora
        let u = motor.escala
        for fio in motor.fios {
            let p = fio.pontos
            guard p.count >= 2 else { continue }
            for i in p.indices {
                let ponto = p[i]
                let idade = agora - ponto.nascimento
                let resto = max(0, 1 - idade / fio.vida)
                let entrada = min(1, idade / 0.08)
                let alfa = ponto.forca * pow(resto, 1.6) * entrada * opacidade
                guard alfa > 0.004 else { continue }
                let inicio = i == 0 ? ponto.posicao : meio(p[i - 1].posicao, ponto.posicao)
                let fim = i == p.count - 1 ? ponto.posicao : meio(ponto.posicao, p[i + 1].posicao)
                var caminho = Path()
                caminho.move(to: inicio)
                caminho.addQuadCurve(to: fim, control: ponto.posicao)
                let largura = (fio.largura + fio.alargamento * CGFloat(idade)) * u * larguraExtra
                gc.stroke(caminho, with: .color(cor.opacity(alfa)),
                          style: StrokeStyle(lineWidth: largura, lineCap: .butt, lineJoin: .round))
            }
        }
    }

    private func meio(_ a: CGPoint, _ b: CGPoint) -> CGPoint {
        CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
    }
}
