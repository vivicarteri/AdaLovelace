#if os(macOS)
import SwiftUI

struct AcoesDoMenu {
    var acenderOuApagar: (() -> Void)?
    var velaAcesa = false
    var teatro: (() -> Void)?
    var foraDaCaixa = false
    var personalizar: (() -> Void)?
}

extension FocusedValues {
    @Entry var acoesDoMenu: AcoesDoMenu?
}

struct ComandosDaVela: Commands {
    @FocusedValue(\.acoesDoMenu) private var acoes

    var body: some Commands {
        CommandMenu("Vela") {
            Button(acoes?.velaAcesa == true ? "Apagar a vela" : "Acender a vela") {
                acoes?.acenderOuApagar?()
            }
            .keyboardShortcut(.space, modifiers: [])
            .disabled(acoes?.acenderOuApagar == nil)

            Button(acoes?.foraDaCaixa == true ? "Voltar para a vela" : "Ver o teatro de sombras") {
                acoes?.teatro?()
            }
            .keyboardShortcut("t", modifiers: .command)
            .disabled(acoes?.teatro == nil)

            Divider()

            Button("Personalizar a vela…") {
                acoes?.personalizar?()
            }
            .keyboardShortcut("e", modifiers: .command)
            .disabled(acoes?.personalizar == nil)
        }
    }
}
#endif
