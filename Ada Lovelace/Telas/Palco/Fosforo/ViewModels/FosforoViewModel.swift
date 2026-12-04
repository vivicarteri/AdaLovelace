import SwiftUI
import TipKit

@MainActor
@Observable
final class FosforoViewModel {
    enum Etapa {
        case guardado, fora, aceso
    }

    private(set) var etapa: Etapa = .guardado
    private(set) var cabeca: CGPoint = .zero
    private(set) var aberturaDaGaveta = MedidasDaCaixaDeFosforos.emRepouso
    private(set) var acendendoSozinho = false
    let fumaca = MotorDeFumaca()

    var foraDaGaveta: Bool { etapa != .guardado }

    @ObservationIgnored private var arraste: (origem: CGPoint, toque: CGPoint)?
    @ObservationIgnored private var risco = RiscoNaLixa()
    @ObservationIgnored private var vigiaDoRisco: Task<Void, Never>?
    @ObservationIgnored private var expiracao: Task<Void, Never>?
    @ObservationIgnored private var acendimentoAutomatico: Task<Void, Never>?

    func tocarNaCaixa(_ layout: LayoutPalco, haptics: Haptics) {
        guard !acendendoSozinho else { return }
        if foraDaGaveta {
            guardar(haptics: haptics, animacao: .easeIn(duration: 0.3))
        } else {
            retirarDaCaixa(layout, haptics: haptics, semAnimarSaida: true)
        }
    }

    func arrastar(origemDoToque: CGPoint, deslocamento: CGSize, layout: LayoutPalco, pavio: CGPoint,
                  reduzirMovimento: Bool, haptics: Haptics, acenderVela: () -> Void) {
        guard foraDaGaveta, !acendendoSozinho else { return }

        if arraste?.toque != origemDoToque {
            arraste = (cabeca, origemDoToque)
            zerarRisco()
        }
        guard let origem = arraste?.origem else { return }
        let ponto = CGPoint(x: origem.x + deslocamento.width, y: origem.y + deslocamento.height)
        cabeca = ponto

        switch etapa {
        case .fora:
            if layout.lixa.insetBy(dx: -10, dy: -14).contains(ponto) {
                riscarNaLixa(ponto, largura: layout.lixa.width, reduzirMovimento: reduzirMovimento, haptics: haptics)
            } else {
                zerarRisco()
                haptics.silenciarSomRiscoFosforo()
            }
        case .aceso:
            if hypot(ponto.x - pavio.x, ponto.y - pavio.y) < max(40, layout.larguraVela * 0.6) {
                guardar(haptics: haptics, animacao: .easeOut(duration: 0.3))
                acenderVela()
            }
        case .guardado:
            break
        }
    }

    func soltar(deslocamento: CGSize, layout: LayoutPalco, haptics: Haptics, aoTocar: () -> Void) {
        arraste = nil
        zerarRisco()
        guard foraDaGaveta, !acendendoSozinho else { return }
        if etapa == .fora {
            haptics.cancelarSomRiscoFosforo()
        }
        if hypot(deslocamento.width, deslocamento.height) < 8 {
            aoTocar()
        } else {
            withAnimation(.spring(duration: 0.5)) { cabeca = layout.repousoDoFosforo }
        }
    }

    func acenderSozinho(_ layout: LayoutPalco, reduzirMovimento: Bool, peloToque: Bool,
                       haptics: Haptics, pontaDoPavio: @escaping () -> CGPoint,
                       acenderVela: @escaping () -> Void) {
        guard !acendendoSozinho else { return }
        haptics.cancelarSomRiscoFosforo()
        arraste = nil
        zerarRisco()

        if reduzirMovimento {
            recolher(animacao: nil, animarGaveta: false)
            haptics.acenderFosforo()
            acenderVela()
            if peloToque { DicaRiscarOFosforo.acendeuPeloToque.sendDonation() }
            return
        }

        acendendoSozinho = true
        acendimentoAutomatico = Task { [weak self] in
            do {
                try await self?.executarAcendimento(layout, haptics: haptics, pontaDoPavio: pontaDoPavio)
            } catch {
                return
            }
            guard let self, !Task.isCancelled else { return }

            recolher(animacao: .easeOut(duration: 0.3))
            haptics.cancelarSomRiscoFosforo()
            acenderVela()
            acendendoSozinho = false
            acendimentoAutomatico = nil
            if peloToque { await DicaRiscarOFosforo.acendeuPeloToque.donate() }
        }
    }

    func guardar(haptics: Haptics, animacao: Animation? = nil) {
        if foraDaGaveta || acendendoSozinho {
            haptics.cancelarSomRiscoFosforo()
        }
        acendimentoAutomatico?.cancel()
        acendimentoAutomatico = nil
        acendendoSozinho = false
        recolher(animacao: animacao)
    }

    private func retirarDaCaixa(_ layout: LayoutPalco, haptics: Haptics, semAnimarSaida: Bool) {
        arraste = nil
        zerarRisco()
        if semAnimarSaida {
            var transacao = Transaction()
            transacao.disablesAnimations = true
            withTransaction(transacao) { cabeca = layout.saidaDoFosforo }
        } else {
            cabeca = layout.saidaDoFosforo
        }
        etapa = .fora
        haptics.tique()
        withAnimation(.easeOut(duration: 0.35)) { aberturaDaGaveta = 1 }
        withAnimation(.spring(duration: 0.55, bounce: 0.25).delay(0.12)) {
            cabeca = layout.repousoDoFosforo
        }
    }

    private func executarAcendimento(_ layout: LayoutPalco, haptics: Haptics,
                                     pontaDoPavio: () -> CGPoint) async throws {
        try Task.checkCancellation()
        if etapa == .guardado {
            retirarDaCaixa(layout, haptics: haptics, semAnimarSaida: false)
            try await Task.sleep(for: .seconds(0.75))
        }

        if etapa == .fora {
            let lixa = layout.lixa
            let esquerda = CGPoint(x: lixa.minX + lixa.width * 0.15, y: lixa.midY)
            let direita = CGPoint(x: lixa.maxX - lixa.width * 0.15, y: lixa.midY)
            withAnimation(.easeInOut(duration: 0.3)) { cabeca = esquerda }
            haptics.prepararSomRiscoFosforo()
            try await Task.sleep(for: .seconds(0.3))

            for passada in 0..<3 {
                haptics.raspar()
                haptics.tocarSomRiscoFosforo(volume: 0.8)
                withAnimation(.easeInOut(duration: 0.22)) {
                    cabeca = passada.isMultiple(of: 2) ? direita : esquerda
                }
                try await Task.sleep(for: .seconds(0.2))
                haptics.silenciarSomRiscoFosforo()
                try await Task.sleep(for: .seconds(0.02))
            }

            acenderPalito(reduzirMovimento: false, haptics: haptics)
            try await Task.sleep(for: .seconds(0.35))
        }

        if etapa == .aceso {
            withAnimation(.easeInOut(duration: 0.8)) { cabeca = pontaDoPavio() }
            try await Task.sleep(for: .seconds(0.85))
        }
    }

    private func riscarNaLixa(_ ponto: CGPoint, largura: CGFloat, reduzirMovimento: Bool, haptics: Haptics) {
        let resultado = risco.registrar(ponto, instante: ProcessInfo.processInfo.systemUptime,
                                        larguraDaLixa: largura, duracaoDoSom: haptics.duracaoDoRisco)

        switch resultado {
        case .iniciou:
            haptics.prepararSomRiscoFosforo()
        case let .deslizou(proporcao, vibra, volume, acende):
            if vibra { haptics.raspar(lentidao: 1 - proporcao) }
            if let volume {
                haptics.tocarSomRiscoFosforo(volume: volume)
            } else {
                haptics.silenciarSomRiscoFosforo()
            }
            if acende {
                zerarRisco()
                acenderPalito(reduzirMovimento: reduzirMovimento, haptics: haptics)
                DicaRiscarOFosforo().invalidate(reason: .actionPerformed)
                return
            }
        }

        vigiaDoRisco?.cancel()
        vigiaDoRisco = Task { [weak self] in
            try? await Task.sleep(for: RiscoNaLixa.tempoParaConsiderarParado)
            guard let self, !Task.isCancelled else { return }
            risco.parar()
            haptics.silenciarSomRiscoFosforo()
        }
    }

    private func zerarRisco() {
        vigiaDoRisco?.cancel()
        vigiaDoRisco = nil
        risco = RiscoNaLixa()
    }

    private func acenderPalito(reduzirMovimento: Bool, haptics: Haptics) {
        etapa = .aceso
        haptics.acenderFosforo()
        fumaca.reduzirMovimento = reduzirMovimento
        fumaca.baforada(fio: nil, forcaDoFio: 0.3)
        expiracao?.cancel()
        expiracao = Task { [weak self] in
            try? await Task.sleep(for: .seconds(10))
            guard let self, !Task.isCancelled, etapa == .aceso else { return }
            haptics.tique()
            guardar(haptics: haptics, animacao: .easeOut(duration: 0.4))
        }
    }

    private func recolher(animacao: Animation?, animarGaveta: Bool = true) {
        expiracao?.cancel()
        expiracao = nil
        arraste = nil
        zerarRisco()
        if etapa == .aceso { fumaca.pararDeSoltar() }
        if foraDaGaveta {
            if let animacao {
                withAnimation(animacao) { etapa = .guardado }
            } else {
                etapa = .guardado
            }
        }
        if aberturaDaGaveta != MedidasDaCaixaDeFosforos.emRepouso {
            if animarGaveta {
                withAnimation(.easeInOut(duration: 0.4).delay(0.1)) {
                    aberturaDaGaveta = MedidasDaCaixaDeFosforos.emRepouso
                }
            } else {
                aberturaDaGaveta = MedidasDaCaixaDeFosforos.emRepouso
            }
        }
    }
}
