import SwiftUI

struct OpcoesParaApagarView: View {
    @AppStorage(Chaves.apagarSoprando) private var apagarSoprando = true
    @AppStorage(Chaves.movimento) private var movimento = true

    var body: some View {
        Section {
            Toggle("Apagar a vela com um sopro (usa o microfone)", isOn: $apagarSoprando)
                .accessibilityInputLabels(["Apagar soprando", "Sopro", "Microfone"])
            #if os(iOS)
            Toggle("Inclinar e virar o aparelho mexem na vela (sensores de movimento)", isOn: $movimento)
                .accessibilityInputLabels(["Usar o movimento do aparelho", "Movimento", "Sensores"])
            #endif
        } header: {
            Text("Jeitos de apagar")
        } footer: {
            #if os(macOS)
            Text("Sopre na direção do microfone do Mac com a vela acesa (se precisar, permita o microfone em Ajustes do Sistema › Privacidade e Segurança › Microfone). Clicar na chama sempre apaga. Com o VoiceOver, as ações da vela também apagam a chama e aceleram o derretimento.")
                .adaFont(.footnote)
            #else
            Text("Sopre na direção da chama com a vela acesa (se precisar, permita o microfone nos Ajustes do aparelho). Com o movimento ligado, inclinar faz a vela derreter mais rápido e virar de cabeça para baixo apaga. Tocar na chama sempre apaga. Com o VoiceOver, as ações da vela também apagam a chama e aceleram o derretimento.")
                .adaFont(.footnote)
            #endif
        }
    }
}
