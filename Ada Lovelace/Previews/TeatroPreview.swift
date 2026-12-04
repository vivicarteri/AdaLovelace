import SwiftUI

struct TeatroView: View {
    var acesa: Bool
    var aberturaCortina: CGFloat
    var zoom: CGFloat

    var body: some View {
        GeometryReader { geo in
            let medidas = MedidasCaixa(tela: geo.size, margens: geo.safeAreaInsets)

            ZStack {
                (acesa ? Color("papel") : Color("fundoEscuro"))
                    .ignoresSafeArea()

                CaixaTeatroView(
                    medidas: medidas,
                    acesa: acesa,
                    aberturaCortina: aberturaCortina,
                    conteudo: AnyView(
                        CenarioView(
                            acesa: acesa,
                            progresso: 0.3,
                            mostrarPersonagens: true,
                            quadro: Quadro(tela: medidas.tela)
                        )
                    )
                )
                .position(medidas.centro)
            }
            .modifier(
                EfeitoCamera(
                    z: zoom,
                    zoomFinal: medidas.zoomFinal,
                    alvo: medidas.alvoDaCamera,
                    tela: medidas.tela
                )
            )
        }
    }
}

#Preview("TeatroView") {
    @Previewable @State var acesa = true
    @Previewable @State var cortina: CGFloat = 1
    @Previewable @State var zoom: CGFloat = 0

    ZStack {
        TeatroView(acesa: acesa, aberturaCortina: cortina, zoom: zoom)

        VStack(spacing: 8) {
            Toggle("Vela acesa", isOn: $acesa)
            Slider(value: $cortina, in: 0...1) { Text("Cortina") }
            Slider(value: $zoom, in: 0...1) { Text("Zoom") }
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
        .padding()
        .frame(maxHeight: .infinity, alignment: .top)
    }
}
