import SwiftUI
import TipKit

struct BarraDoAtelieView: View {
    @Bindable var modelo: AtelieViewModel
    let fechar: () -> Void
    let confirmar: (VelaConfig) -> Void

    var body: some View {
        VStack {
            HStack {
                BotaoRedondo(icone: "xmark", rotulo: "Fechar sem salvar", tamanho: 44,
                             comandosDeVoz: ["Fechar", "Cancelar", "Sair"]) {
                    modelo.solicitarSaida(fechar)
                }
                .confirmationDialog("Sair sem salvar?", isPresented: $modelo.confirmarSaida, titleVisibility: .visible) {
                    Button("Descartar alterações", role: .destructive, action: fechar)
                    Button("Continuar editando", role: .cancel) {}
                } message: {
                    Text("As mudanças que você fez na vela vão se perder.")
                }
                Spacer()
                BotaoRedondo(icone: "checkmark", rotulo: "Confirmar", tamanho: 44,
                             comandosDeVoz: ["Salvar", "Pronto"]) {
                    modelo.confirmar(confirmar)
                }
            }
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }
}
