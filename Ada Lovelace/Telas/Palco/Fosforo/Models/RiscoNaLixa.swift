import CoreGraphics

struct RiscoNaLixa {
    enum Resultado {
        case iniciou
        case deslizou(proporcao: Float, vibra: Bool, volume: Float?, acende: Bool)
    }

    static let tempoParaConsiderarParado: Duration = .milliseconds(60)

    private var ultimaAmostra: (ponto: CGPoint, instante: Double)?
    private var ancora: CGFloat?
    private var velocidade: CGFloat = 0
    private var caminhoTotal: CGFloat = 0

    mutating func registrar(_ ponto: CGPoint, instante: Double, larguraDaLixa: CGFloat,
                           duracaoDoSom: Double) -> Resultado {
        let anterior = ultimaAmostra
        ultimaAmostra = (ponto, instante)
        guard let anterior else { return .iniciou }

        let distanciaParaAcender = larguraDaLixa * 0.55
        let velocidadeMinima = distanciaParaAcender / CGFloat(max(0.1, duracaoDoSom))
        let intervalo = max(instante - anterior.instante, 1.0 / 240.0)
        let deslocamentoX = ponto.x - anterior.ponto.x
        let instantanea = abs(deslocamentoX) / CGFloat(intervalo)

        if velocidade == 0 {
            velocidade = instantanea
        } else {
            let peso = CGFloat(min(1, intervalo / 0.04))
            velocidade += (instantanea - velocidade) * peso
        }

        let proporcao = Float(min(1, velocidade / max(1, velocidadeMinima)))
        let passosAnteriores = Int(caminhoTotal / 18)
        caminhoTotal += hypot(deslocamentoX, ponto.y - anterior.ponto.y)
        let vibra = Int(caminhoTotal / 18) > passosAnteriores
        let volume = velocidade < 20 ? nil : 0.35 + 0.65 * proporcao

        let acende: Bool
        if velocidade >= velocidadeMinima {
            let origem = ancora ?? anterior.ponto.x
            ancora = origem
            acende = abs(ponto.x - origem) >= distanciaParaAcender
        } else {
            ancora = nil
            acende = false
        }
        return .deslizou(proporcao: proporcao, vibra: vibra, volume: volume, acende: acende)
    }

    mutating func parar() {
        velocidade = 0
        ancora = nil
    }
}
