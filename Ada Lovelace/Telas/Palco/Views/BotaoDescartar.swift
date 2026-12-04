import SwiftUI

struct BotaoDescartar: View {
    var tamanho: CGFloat = 52
    var haptics: Haptics
    var anel: Double? = nil
    var derreter: ((Bool) -> Void)? = nil
    var pedirConfirmacao: (() -> Void)? = nil
    var descartar: () -> Void

    @State private var segurando = false
    @State private var confirmar = false
    private var duracao: TimeInterval { 1 }
    private var modoDerreter: Bool { derreter != nil }

    private var pressao: PressaoParaDescartar {
        PressaoParaDescartar(haptics: haptics, derreter: derreter, descartar: descartar,
                            segurando: $segurando, duracao: duracao)
    }

    var body: some View {
        ZStack {
            Circle().fill(Color("papel"))
            Circle().stroke(Color("tinta"), lineWidth: 2)
            Circle()
                .trim(from: 0, to: modoDerreter ? CGFloat(anel ?? 0) : (segurando ? 1 : 0))
                .stroke(Color("cortinaDark"), style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .padding(3)
            Arte("iconeDescartar") {
                ZStack {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .adaFont(.iconButtonProminent, containerSize: tamanho)
                    Image(systemName: "flame.fill")
                        .adaFont(.iconButtonDetail, containerSize: tamanho)
                }
                .foregroundStyle(Color("tinta"))
            }
            .frame(width: tamanho * 0.6, height: tamanho * 0.6)
        }
        .frame(width: tamanho, height: tamanho)
        .scaleEffect(segurando && modoDerreter ? 0.92 : 1)
        .shadow(color: .black.opacity(0.3), radius: 4, y: 2)
        .contentShape(Circle())
        .cursorDeClique()
        .simultaneousGesture(TapGesture().onEnded(pressao.tocar))
        .onLongPressGesture(minimumDuration: modoDerreter ? 3600 : duracao, maximumDistance: 30,
                            perform: pressao.concluir, onPressingChanged: pressao.pressionar)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(modoDerreter ? "Derreter a vela até o fim" : "Vela nova")
        .accessibilityHint(modoDerreter ? "Pede confirmação antes de derreter" : "Joga esta vela fora e coloca uma nova")
        .accessibilityInputLabels(modoDerreter
                                  ? ["Derreter a vela até o fim", "Derreter a vela", "Descartar vela", "Descartar"]
                                  : ["Vela nova", "Descartar vela", "Colocar vela nova"])
        .accessibilityAddTraits(.isButton)
        .accessibilityAction {
            if let pedirConfirmacao { pedirConfirmacao() } else { confirmar = true }
        }
        .confirmationDialog(modoDerreter ? "Derreter a vela até o fim?" : "Colocar uma vela nova?",
                            isPresented: $confirmar, titleVisibility: .visible) {
            BotoesDeDerreter(modoDerreter: modoDerreter, confirmar: descartar)
        }
    }
}

#Preview("Em uso · Ícone de descarte com símbolos do sistema", traits: .sizeThatFitsLayout) {
    BotaoDescartar(tamanho: 60, haptics: Haptics(), anel: 0.35, derreter: { _ in },
                   pedirConfirmacao: {}, descartar: {})
        .padding(28)
        .background(Color("fundoEscuro"))
}
