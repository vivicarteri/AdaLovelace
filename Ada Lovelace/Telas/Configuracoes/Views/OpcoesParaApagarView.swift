import SwiftUI

struct OpcoesParaApagarView: View {
    @AppStorage(Chaves.apagarSoprando) private var apagarSoprando = true
    @AppStorage(Chaves.movimento) private var movimento = true

    var body: some View {
        Section {
            Toggle("Apagar a vela com um sopro", isOn: $apagarSoprando)
                .accessibilityInputLabels(["Apagar soprando", "Sopro", "Microfone"])
            Toggle("Virar o aparelho mexem na vela", isOn: $movimento)
                .accessibilityInputLabels(["Usar o movimento do aparelho", "Movimento", "Sensores"])
        } header: {
            Text("Jeitos de apagar")
        }
    }
}
