import SwiftUI

struct ConfiguracoesView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        #if os(macOS)
        formulario
            .formStyle(.grouped)
            .frame(width: 480)
            .fixedSize(horizontal: false, vertical: true)
            .tint(Color("cortina"))
        #else
        NavigationStack {
            formulario
            .navigationTitle("Configurações")
            .toolbarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Configurações").adaFont(.sectionTitle)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("OK") { dismiss() }
                }
            }
        }
        .tint(Color("cortina"))
        #endif
    }

    private var formulario: some View {
        Form {
            OpcoesDeSomView()
            OpcoesParaApagarView()
            OpcoesDeTesteView()
        }
    }
}

#Preview {
    ConfiguracoesView()
}
