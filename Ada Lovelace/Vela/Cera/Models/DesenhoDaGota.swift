import SwiftUI

struct DesenhoDaGota {
    let fim: CGFloat

    func desenhar(_ e: Escorrido, agora: Date, em gc: inout GraphicsContext) {
        let (yC, raio) = e.cabeca(agora: agora, fim: fim)
        let yJ = e.y - e.largura * 0.6
        let yT = max(yJ, yC - e.comprimento)
        let preso = 1 - suave((yC - e.comprimento - yJ) / 50)
        let alto = max(1, yC - yT)
        let fundoGota = raio * 1.1
        let yF = yC + fundoGota

        func meia(_ y: CGFloat) -> CGFloat {
            let u = min(1, max(0, (yC - y) / max(alto, e.comprimento * 0.6)))
            return raio * (1 - 0.5 * pow(u, 1.3)) * (1 + 0.06 * CGFloat(sin(Double(y) / 23 + e.semente)))
        }
        func aberta(_ y: CGFloat) -> CGFloat {
            let solta = suave((y - yT) / (alto * 0.55))
            return solta + (1 - solta) * preso
        }

        var esquerda: [CGPoint] = [], direita: [CGPoint] = []
        var y = yT
        while y < yC {
            let c = e.centro(y), w = meia(y)
            esquerda.append(CGPoint(x: c - w, y: y))
            direita.append(CGPoint(x: c + w, y: y))
            y += 3
        }
        let cb = e.centro(yC)
        var fundo: [CGPoint] = []
        for i in 0...20 {
            let a = Double.pi * Double(i) / 20
            fundo.append(CGPoint(x: cb - raio * CGFloat(cos(a)), y: yC + fundoGota * CGFloat(sin(a))))
        }
        var forma = Path()
        forma.addLines(esquerda + fundo + direita.reversed())
        forma.closeSubpath()

        let de = CGPoint(x: 0, y: yT), ate = CGPoint(x: 0, y: yF)
        func degrade(_ cor: (CGFloat) -> Color) -> GraphicsContext.Shading {
            .linearGradient(Gradient(stops: (0...20).map { i in
                let k = CGFloat(i) / 20
                return .init(color: cor(yT + (yF - yT) * k), location: k)
            }), startPoint: de, endPoint: ate)
        }

        gc.fill(forma, with: degrade { y in Color("corpoDaGota").opacity(Double(0.6 * aberta(y))) })
        gc.fill(forma, with: degrade { y in Color("sombraDaGota").opacity(Double(0.45 * aberta(y))) })
        let sombra = degrade { y in Color("sombraDaGota").opacity(Double(0.3 * aberta(y))) }
        for passo in [0.3, 0.55, 0.8] as [CGFloat] {
            gc.fill(forma.intersection(forma.offsetBy(dx: raio * 2 * passo, dy: -1.5)), with: sombra)
        }
        func traco(_ p: CGPoint) -> CGFloat {
            if p.y > yC { return 3.0 + 1.4 * min(1, (p.y - yC) / fundoGota) }
            let u = min(1, max(0, (yC - p.y) / alto))
            return 3.0 - 1.5 * u * (1 - preso)
        }
        let metade = fundo.count / 2
        let tinta = degrade { y in Color("tintaDaGota").opacity(Double(aberta(y))) }
        gc.fill(fita(esquerda + fundo[...metade], traco), with: tinta)
        gc.fill(fita(Array(fundo[metade...]) + direita.reversed(), traco), with: tinta)
    }

    private func fita(_ p: [CGPoint], _ grossura: (CGPoint) -> CGFloat) -> Path {
        guard p.count > 1 else { return Path() }
        var dentro: [CGPoint] = [], fora: [CGPoint] = []
        for i in p.indices {
            let a = p[max(0, i - 1)], b = p[min(p.count - 1, i + 1)]
            var nx = -(b.y - a.y), ny = b.x - a.x
            let n = max(0.0001, (nx * nx + ny * ny).squareRoot())
            nx /= n; ny /= n
            let g = grossura(p[i])
            dentro.append(CGPoint(x: p[i].x - nx * 0.6, y: p[i].y - ny * 0.6))
            fora.append(CGPoint(x: p[i].x + nx * g, y: p[i].y + ny * g))
        }
        var path = Path()
        path.addLines(dentro + fora.reversed())
        path.closeSubpath()
        return path
    }
}

private func suave(_ x: CGFloat) -> CGFloat {
    let k = min(1, max(0, x))
    return k * k * (3 - 2 * k)
}
