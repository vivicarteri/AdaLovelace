import SwiftUI
import TipKit

struct ControlesDoPalcoView: View {
    @Bindable var modelo: PalcoViewModel
    @EnvironmentObject private var sessao: SessaoVela
    let g: LayoutPalco

    var body: some View {
        let estado = sessao.estado

        return ZStack {
            ZStack {
                if estado == .nova && !modelo.trocando {
                    BotaoRedondo(icone: "paintbrush.pointed", rotulo: "Personalizar vela", tamanho: 60,
                                 comandosDeVoz: ["Abrir personalização", "Personalizar", "Ateliê"]) {
                        modelo.abrirPersonalizacao()
                    }
                    .transition(entradaPelaEsquerda)
                } else if estado != .nova && estado != .acabou && !modelo.trocando {
                    BotaoDescartar(tamanho: 60, haptics: sessao.haptics,
                                   anel: sessao.progresso,
                                   derreter: modelo.ajustarDerretimento,
                                   pedirConfirmacao: modelo.pedirConfirmacaoParaDerreter,
                                   descartar: modelo.derreterAteOFim)
                        .transition(entradaPelaEsquerda)
                }
            }
            .accessibilitySortPriority(2)
            .confirmationDialog("Derreter a vela até o fim?", isPresented: $modelo.confirmarDerreter,
                                titleVisibility: .visible) {
                BotoesDeDerreter(confirmar: modelo.derreterAteOFim)
            }
            .position(x: g.botaoBaixoX, y: g.botaoBaixoY)

            if (estado == .nova || estado == .apagada) && !modelo.trocando {
                CaixaDeFosforosNoPalcoView(
                    largura: g.larguraCaixa,
                    abertura: modelo.controleFosforo.aberturaDaGaveta,
                    aoTocar: { modelo.controleFosforo.tocarNaCaixa(g, haptics: sessao.haptics) },
                    aoAcender: { modelo.acendimentoDaVela.acender(g) }
                )
                    .position(g.caixa)
                    .transition(entradaPelaDireita)
            }
        }
        .animation(.spring(duration: 0.6), value: estado)
        .animation(.spring(duration: 0.6), value: modelo.trocando)
        .animation(.spring(duration: 0.5, bounce: 0.35), value: modelo.controleFosforo.etapa)
    }

    private var entradaPelaEsquerda: AnyTransition {
        modelo.reduzirMovimento ? .opacity : .move(edge: .leading).combined(with: .opacity)
    }

    private var entradaPelaDireita: AnyTransition {
        modelo.reduzirMovimento ? .opacity : .move(edge: .trailing).combined(with: .opacity)
    }
}
