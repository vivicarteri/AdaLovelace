import SwiftUI

struct ControleDeVelocidadeView: View {
    let titulo: LocalizedStringKey
    @Binding var valor: Double

    var body: some View {
        let multiplicador = Int(valor)
        return VStack(alignment: .leading) {
            Text("\(Text(titulo)) (\(multiplicador)×)")
            Slider(value: $valor, in: 2...100, step: 1) {
                Text(titulo)
            } minimumValueLabel: {
                Text("2×")
            } maximumValueLabel: {
                Text("100×")
            }
            .accessibilityValue("\(multiplicador) vezes mais rápido")
        }
    }
}
