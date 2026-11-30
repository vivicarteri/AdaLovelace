import SwiftUI

@MainActor
@Observable
final class CeraViewModel {
    private(set) var escorridos: [Escorrido] = []
    private var quadroAtual = 0
    var fimAtual: CGFloat = 760

    func preparar(quadro: Int, fim: CGFloat) {
        quadroAtual = quadro
        fimAtual = fim
    }

    func atualizarQuadro(_ antigo: Int, _ novo: Int, acesa: Bool, reduzirMovimento: Bool) {
        quadroAtual = novo
        if novo < antigo {
            escorridos.removeAll()
            return
        }
        guard acesa, !reduzirMovimento else { return }
        let pontas = CeraPontas.porQuadro[novo]
        for ponta in CeraPontas.porQuadro[antigo]
        where !pontas.contains(where: { abs($0[0] - ponta[0]) < 22 && $0[1] > ponta[1] - 30 }) {
            soltar(de: ponta)
        }
    }

    func animarGotas(acesa: Bool, reduzirMovimento: Bool) async {
        if reduzirMovimento {
            escorridos.removeAll()
            return
        }
        var espera = Double.random(in: 1.5...3)
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(acesa ? espera : 2))
            if Task.isCancelled { break }
            escorridos.removeAll { $0.saiu(fim: fimAtual) }
            guard acesa else {
                if escorridos.isEmpty { break }
                continue
            }
            espera = .random(in: 4...8)
            if let ponta = CeraPontas.porQuadro[quadroAtual].shuffled().first(where: livre) {
                soltar(de: ponta)
            }
        }
    }

    private func livre(_ p: [CGFloat]) -> Bool {
        p.count == 3 && p[0] > 115 && p[0] < 275
            && !escorridos.contains { abs($0.x - p[0]) < 20 && $0.saindo(agora: .now) }
    }

    private func soltar(de p: [CGFloat]) {
        guard livre(p) else { return }
        escorridos.append(Escorrido(
            inicio: .now, x: p[0], y: p[1], largura: min(max(p[2], 14), 60),
            semente: .random(in: 0...(2 * .pi)),
            curva: .random(in: 2...5),
            inclinacao: .random(in: -0.015...0.015),
            onda: .random(in: 90...150),
            velocidade: .random(in: 75...110),
            comprimento: .random(in: 130...200)))
    }
}
