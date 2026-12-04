import SwiftUI

struct CaixaDeFosforosNoPalcoView: View {
    let largura: CGFloat
    let abertura: CGFloat
    let aoTocar: () -> Void
    let aoAcender: () -> Void

    var body: some View {
        let altura = MedidasDaCaixaDeFosforos.altura(largura: largura)
        ZStack(alignment: .leading) {
            Image("gavetaFosforos")
                .resizable()
                .frame(width: MedidasDaCaixaDeFosforos.larguraDaGaveta(largura: largura), height: altura)
                .offset(x: MedidasDaCaixaDeFosforos.desvioDaGaveta(largura: largura, aberta: abertura))

            Image("caixaFosforo")
                .resizable()
                .scaledToFit()
                .frame(width: largura, height: altura)
        }
        .frame(width: largura, height: altura, alignment: .leading)
        .contentShape(Rectangle())
        .onTapGesture(perform: aoTocar)
        .cursorDeClique(destaque: false)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Acender vela")
        .accessibilityHint("Abre a caixa de fósforos, risca um fósforo e acende o pavio")
        .accessibilityInputLabels(["Acender vela", "Acender fósforo", "Caixa de fósforos", "Acender"])
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(.default, aoAcender)
        .accessibilitySortPriority(2)
    }
}

#Preview("Caixa de fósforos com arte") {
    @Previewable @State var aberta: CGFloat = MedidasDaCaixaDeFosforos.emRepouso
    let largura: CGFloat = 150
    VStack(spacing: 40) {
        CaixaDeFosforosNoPalcoView(largura: largura, abertura: aberta, aoTocar: {}, aoAcender: {})
            .padding(.leading, MedidasDaCaixaDeFosforos.corrida(largura: largura))
        Slider(value: $aberta, in: 0...1) { Text("Gaveta") }
        Text("aberta: \(Double(aberta), specifier: "%.2f")  (em repouso: \(Double(MedidasDaCaixaDeFosforos.emRepouso), specifier: "%.2f"))")
            .adaFont(.caption)
            .foregroundStyle(Color("papel"))
    }
    .padding(30)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color("fundoEscuro"))
}
