import SwiftUI
import Foundation
import TipKit

extension AtelieViewModel {
    private static let acimaDoDedo: CGFloat = 36
    private static let alturaDoPulinhoDaAlmofada: CGFloat = alturaDoPulinho / 2
    private static let duracaoDaEntrada: Double = 0.35
    private static let giroNaQueda: Double = 120
    private static let alemDaBorda: CGFloat = 80
    private static let duracaoDaQueda: Double = 0.55

    func arrastar(tipo: TipoEnfeite, tiradoDe: Enfeite?, daCaixinha: Int?, location: CGPoint) {
        let ponto = CGPoint(x: location.x, y: location.y - Self.acimaDoDedo)
        if arrastando == nil {
            arrastando = EnfeiteEmArraste(tipo: tipo, ponto: ponto, tiradoDe: tiradoDe, daCaixinha: daCaixinha,
                                    estilo: tiradoDe?.desenho ?? Self.estiloDaPeca(tipo, daCaixinha))
        } else if arrastando?.caindo == false {
            arrastando?.ponto = ponto
        }
    }

    func soltar(_ g: LayoutAtelie) {
        guard var item = arrastando, !item.caindo else { return }
        var nova = rascunho
        let alturaCheia = g.alturaCheia(nova.posicaoSlider)

        if let antigo = item.tiradoDe {
            nova.enfeites.removeAll { $0.id == antigo.id }
        }

        let encostou = abs(item.ponto.x - g.centroX) <= g.larguraVela * 0.5 + 24
            && item.ponto.y >= g.baseY - alturaCheia - 6
            && item.ponto.y <= g.baseY
        let altura = Double((g.baseY - item.ponto.y) / alturaCheia)
        let lado: Double = item.ponto.x < g.centroX ? -1 : 1

        let tamanho = TamanhoEnfeite.daVela(largura: g.larguraVela, alturaCheia: alturaCheia)
        let empurraoMaximo = 2.5 * (tamanho.acima(item.tipo) + tamanho.abaixo(item.tipo))
        let lugar = encostou ? nova.acomodar(item.tipo, altura: altura, lado: lado, tamanho: tamanho,
                                             distanciaMaxima: empurraoMaximo) : nil

        if let lugar {
            if let antigo = item.tiradoDe,
               abs(antigo.altura - lugar) > 0.02 || (antigo.lado < 0) != (lado < 0) {
                nova.marcas.append(Marca(altura: antigo.altura, lado: antigo.lado))
            }
            nova.enfeites.append(Enfeite(tipo: item.tipo, altura: lugar, lado: lado, estilo: item.estilo))
            if item.tipo == .alfinete, let vaga = item.daCaixinha {
                vagasUsadas.insert(vaga)
            }
            rascunho = nova
            arrastando = nil
            haptics.tique()
            if item.tipo == .alfinete { DicaArrastarAlfinete().invalidate(reason: .actionPerformed) }
            if abs(lugar - altura) > 0.02 {
                anunciar("Objeto reorganizado para evitar sobreposição")
            }
        } else {
            var semAnimacao = Transaction()
            semAnimacao.disablesAnimations = true
            var vagaDeVolta: Int?
            withTransaction(semAnimacao) {
                if let antigo = item.tiradoDe {
                    nova.marcas.append(Marca(altura: antigo.altura, lado: antigo.lado))
                    if antigo.tipo == .alfinete, let vaga = vagaQueVaiVoltar(antigo.desenho) {
                        vagaDeVolta = vaga
                        vagasVoltando[vaga] = false
                        vagasUsadas.remove(vaga)
                    }
                } else if item.tipo == .alfinete, let vaga = item.daCaixinha {
                    vagaDeVolta = vaga
                    vagasVoltando[vaga] = false
                }
            }
            rascunho = nova
            item.caindo = true
            arrastando = item
            let duracao: Double
            let ateABorda: Double
            if reduzirMovimento {
                duracao = 0.25
                ateABorda = duracao
                withAnimation(.easeOut(duration: duracao)) { arrastando?.visivel = false }
            } else {
                duracao = Self.duracaoDaQueda
                let lado: Double = item.ponto.x < g.centroX ? -1 : 1
                let fim = g.tamanho.height + Self.alemDaBorda
                let meio = MedidasDoEnfeite.alturaDoAlfinete(item.tipo, estilo: item.estilo, largura: g.larguraVela)
                    - MedidasDoEnfeite.alturaDesenho(item.tipo, estilo: item.estilo, largura: g.larguraVela) / 2
                let caminho = Double((g.fundoDaTela - meio - item.ponto.y) / max(1, fim - item.ponto.y))
                ateABorda = duracao * Self.tempoNaCurvaEaseIn(paraCaminho: caminho)
                withAnimation(.easeIn(duration: duracao)) {
                    arrastando?.ponto = CGPoint(x: item.ponto.x, y: fim)
                    arrastando?.giro = lado * Self.giroNaQueda
                }
            }
            haptics.caiuNoPote(depois: ateABorda)
            anunciar("Objeto retornado à caixinha")
            Task {
                try? await Task.sleep(for: .seconds(duracao))
                arrastando = nil
                guard let vaga = vagaDeVolta else { return }
                try? await Task.sleep(for: .seconds(0.1))
                withAnimation(.easeOut(duration: Self.duracaoDaEntrada)) { vagasVoltando[vaga] = true }
                try? await Task.sleep(for: .seconds(Self.duracaoDaEntrada))
                haptics.tique()
                vagasVoltando[vaga] = nil
            }
        }
    }

    private static func tempoNaCurvaEaseIn(paraCaminho fracao: Double) -> Double {
        let alvo = max(0, min(1, fracao))
        var baixo = 0.0, alto = 1.0
        for _ in 0..<30 {
            let meio = (baixo + alto) / 2
            if UnitCurve.easeIn.value(at: meio) < alvo { baixo = meio } else { alto = meio }
        }
        return (baixo + alto) / 2
    }

    var fatorDoPulinho: CGFloat { reduzirMovimento ? 0.5 : 1 }
    private var voltaDoPulinho: Animation {
        reduzirMovimento ? .easeIn(duration: 0.12) : .spring(duration: 0.35, bounce: 0.5)
    }

    func puloDaAlmofada(_ almofada: Int) -> CGFloat {
        almofadaPulando == almofada ? fatorDoPulinho * Self.alturaDoPulinhoDaAlmofada : 0
    }

    func pularAlfinete(_ vaga: Int) {
        contarToqueNasAlmofadas()
        withAnimation(.easeOut(duration: 0.12)) { alfinetePulando = vaga }
        Task {
            try? await Task.sleep(for: .seconds(0.12))
            guard alfinetePulando == vaga else { return }
            withAnimation(voltaDoPulinho) { alfinetePulando = nil }
        }
    }

    func pularAlmofada(_ almofada: Int) {
        contarToqueNasAlmofadas()
        withAnimation(.easeOut(duration: 0.12)) { almofadaPulando = almofada }
        Task {
            try? await Task.sleep(for: .seconds(0.12))
            guard almofadaPulando == almofada else { return }
            withAnimation(voltaDoPulinho) { almofadaPulando = nil }
        }
    }

    func contarToqueNasAlmofadas() {
        Task { await DicaArrastarAlfinete.tocouNasAlmofadas.donate() }
    }
}
