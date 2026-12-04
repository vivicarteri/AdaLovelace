import SwiftUI

struct BotaoRedondo: View {
    var icone: String
    var rotulo: String
    var tamanho: CGFloat = 52
    var comandosDeVoz: [String] = []
    var dica: String? = nil
    var acao: () -> Void

    var body: some View {
        Button(action: acao) {
            Image(systemName: icone)
                .adaFont(.iconButton, containerSize: tamanho)
                .foregroundStyle(Color("tinta"))
                .frame(width: tamanho, height: tamanho)
                .background(Circle().fill(Color("papel")))
                .overlay(Circle().stroke(Color("tinta"), lineWidth: 2))
                .shadow(color: .black.opacity(0.3), radius: 4, y: 2)
        }
        .buttonStyle(.plain)
        .cursorDeClique()
        .accessibilityLabel(rotulo)
        .accessibilityHint(dica ?? "")
        .accessibilityInputLabels([rotulo] + comandosDeVoz)
    }
}

#Preview("BotaoRedondo", traits: .sizeThatFitsLayout) {
    HStack(spacing: 20) {
        BotaoRedondo(icone: "gearshape", rotulo: "Configurações", tamanho: 44) {}
        BotaoRedondo(icone: "xmark", rotulo: "Fechar") {}
        BotaoRedondo(icone: "paintbrush.pointed", rotulo: "Personalizar vela", tamanho: 60) {}
    }
    .padding(30)
    .background(Color("fundoEscuro"))
}

#Preview("BotaoDescartar", traits: .sizeThatFitsLayout) {
    VStack(spacing: 12) {
        BotaoDescartar(tamanho: 60, haptics: Haptics()) { print("Descartou a vela") }
        Text("Segure por 1 segundo")
            .adaFont(.caption)
            .foregroundStyle(Color("papel"))
    }
    .padding(30)
    .background(Color("fundoEscuro"))
}
