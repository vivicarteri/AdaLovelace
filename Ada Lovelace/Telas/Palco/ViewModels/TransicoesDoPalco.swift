import SwiftUI
import TipKit

extension PalcoViewModel {
    func abrirPersonalizacao() {
        controleFosforo.guardar(haptics: sessao.haptics)
        trocarComCortina { self.personalizando = true }
    }

    func sairDaCaixa() {
        guard sessao.estado == .acesa || sessao.estado == .apagada,
              !trocando, !trocandoCena, !controleFosforo.acendendoSozinho, !sessao.foraDaCaixa else { return }
        controleFosforo.guardar(haptics: sessao.haptics)
        if reduzirMovimento {
            aberturaCaixa = 0
            camera = 0
            withAnimation(.easeInOut(duration: 0.5)) { sessao.foraDaCaixa = true }
            return
        }
        trocandoCena = true
        Task {
            withAnimation(.easeOut(duration: 0.18)) { mostrarBotoes = false }
            try? await Task.sleep(for: .seconds(0.22))

            camera = 1
            aberturaCaixa = 1
            mostrarMiniatura = true
            cameraAtiva = true
            try? await Task.sleep(for: .seconds(0.03))

            withAnimation(.easeInOut(duration: 1.5)) {
                camera = 0
                aberturaCaixa = 0
            }
            try? await Task.sleep(for: .seconds(1.75))

            sessao.foraDaCaixa = true
            mostrarMiniatura = false
            cameraAtiva = false
            trocandoCena = false
            withAnimation(.easeIn(duration: 0.3)) { mostrarBotoes = true }
        }
    }

    func entrarNaCaixa() {
        guard sessao.foraDaCaixa, !trocandoCena else { return }
        if reduzirMovimento {
            withAnimation(.easeInOut(duration: 0.5)) { sessao.foraDaCaixa = false }
            return
        }
        trocandoCena = true
        Task {
            withAnimation(.easeOut(duration: 0.18)) { mostrarBotoes = false }
            try? await Task.sleep(for: .seconds(0.22))

            camera = 0
            aberturaCaixa = 0
            mostrarMiniatura = true
            cameraAtiva = true
            try? await Task.sleep(for: .seconds(0.03))

            withAnimation(.easeInOut(duration: 1.5)) {
                aberturaCaixa = 1
                camera = 1
            }
            try? await Task.sleep(for: .seconds(1.6))

            sessao.foraDaCaixa = false
            cameraAtiva = false
            mostrarMiniatura = false
            camera = 0
            aberturaCaixa = 0
            trocandoCena = false
            withAnimation(.easeIn(duration: 0.3)) { mostrarBotoes = true }
        }
    }

    func trocarComCortina(_ mudanca: @escaping () -> Void) {
        guard !trocandoCena else { return }
        if reduzirMovimento {
            withAnimation(.easeInOut(duration: 0.4)) { mudanca() }
            return
        }
        trocandoCena = true
        Task {
            withAnimation(.easeIn(duration: 0.7)) { cortinaTela = true }
            try? await Task.sleep(for: .seconds(0.75))
            mudanca()
            try? await Task.sleep(for: .seconds(0.15))
            withAnimation(.easeOut(duration: 0.7)) { cortinaTela = false }
            try? await Task.sleep(for: .seconds(0.7))
            trocandoCena = false
        }
    }

    func apagarTocandoNaChama() {
        guard sessao.estado == .acesa, !trocando, !trocandoCena else { return }
        sessao.apagar(jeito: .toque)
    }

    func descartar() {
        guard !trocando else { return }
        let estavaAcesa = sessao.estado == .acesa

        let jaAcabou = sessao.estado == .acabou
        trocando = true
        controleFosforo.guardar(haptics: sessao.haptics)
        sessao.haptics.pararChama()
        if estavaAcesa {
            sessao.haptics.apagar()
            fumacaDaTroca = Date()
        }
        Task {
            if estavaAcesa { try? await Task.sleep(for: .seconds(0.8)) }
            if jaAcabou {
                var semAnimacao = Transaction()
                semAnimacao.disablesAnimations = true
                withTransaction(semAnimacao) { cortinaFechada = true }
            } else {
                if !reduzirMovimento {
                    withAnimation(.easeIn(duration: 0.9)) { afundando = true }
                }
                try? await Task.sleep(for: .seconds(0.9))
                withAnimation(.easeInOut(duration: 0.9)) { cortinaFechada = true }
                try? await Task.sleep(for: .seconds(1.0))
            }

            if !afundando {
                withAnimation(.easeOut(duration: Self.duracaoDoTocoSumindo)) { velaNovaVisivel = false }
                try? await Task.sleep(for: .seconds(Self.duracaoDoTocoSumindo))
            }

            var semAnimacao = Transaction()
            semAnimacao.disablesAnimations = true
            withTransaction(semAnimacao) {
                sessao.descartar()
                fumacaDaTroca = nil
                fumacaDoFim = nil
                afundando = !reduzirMovimento
                velaNovaVisivel = !reduzirMovimento
            }
            if reduzirMovimento {
                withAnimation(.easeOut(duration: 0.6)) { velaNovaVisivel = true }
                try? await Task.sleep(for: .seconds(0.6))
            } else {
                try? await Task.sleep(for: .milliseconds(50))
                withAnimation(.easeOut(duration: 1.1)) { afundando = false }
                try? await Task.sleep(for: .seconds(1.1))
            }
            trocando = false
        }
    }
    func terminarGestoDeZoom(_ valor: MagnifyGesture.Value) {
    guard !personalizando, !trocandoCena, !trocando else { return }
    if sessao.foraDaCaixa && valor.magnification > 1.3 {
        DicaEntrarNaCaixa().invalidate(reason: .actionPerformed)
        entrarNaCaixa()
    } else if podeSairDaCaixa && valor.magnification < 0.75 {
        DicaSairDaCaixa().invalidate(reason: .actionPerformed)
        sairDaCaixa()
    }
    }

    func prepararPalco() {
        cortinaFechada = sessao.estado == .acabou || sessao.estado == .nova

        if sessao.estado == .acabou {
            Task {
                try? await Task.sleep(for: .seconds(0.6))
                if sessao.estado == .acabou { descartar() }
            }
        }
    }

    func atualizarPalco(_ novo: EstadoVela) {
        if novo != .nova && novo != .apagada { controleFosforo.guardar(haptics: sessao.haptics) }

        if novo == .acesa && cortinaFechada {
            withAnimation(.easeInOut(duration: 1.6)) { cortinaFechada = false }
        }
        if novo == .acabou && sessao.foraDaCaixa {
            entrarNaCaixa()
        }
        if novo == .acabou {
            fumacaDoFim = Date()
            Task {
                try? await Task.sleep(for: .seconds(1.5))
                withAnimation(.easeInOut(duration: 1.6)) { cortinaFechada = true }

                try? await Task.sleep(for: .seconds(1.8))
                if sessao.estado == .acabou { descartar() }
            }
        }
    }
}
