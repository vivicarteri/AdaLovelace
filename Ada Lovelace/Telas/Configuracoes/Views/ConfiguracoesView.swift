import SwiftUI

struct ConfiguracoesView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                OpcoesDeSomView()
                OpcoesParaApagarView()
                OpcoesDeTesteView()
            }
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
    }

}

#Preview {
    ConfiguracoesView()
}
