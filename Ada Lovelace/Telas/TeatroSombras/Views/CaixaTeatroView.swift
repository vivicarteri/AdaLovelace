import SwiftUI

struct CaixaTeatroView: View {
    var medidas: MedidasCaixa
    var acesa: Bool
    var aberturaCortina: CGFloat
    var conteudo: AnyView? = nil

    var body: some View {
        let caixa = medidas.caixa
        let fundo = medidas.fundo
        let mini = medidas.miniatura
        let desvioDoPalco = CGSize(
            width: medidas.centroDaAbertura.x - medidas.centro.x - (fundo.midX - caixa.width / 2),
            height: medidas.centroDaAbertura.y - medidas.centro.y - (fundo.midY - caixa.height / 2)
        )

        ZStack {
            ZStack {
                Color("fundoEscuro")
                if let conteudo {
                    conteudo
                        .frame(width: medidas.telaCheia.width, height: medidas.telaCheia.height)
                        .scaleEffect(1 / max(medidas.zoomFinal, 1))
                        .frame(width: mini.width, height: mini.height)
                        .clipped()
                        .offset(desvioDoPalco)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
                CortinaCaixa(
                    abertura: aberturaCortina,
                    sobra: max(0, (fundo.width - mini.width) / 2),
                    arte: CortinaLateralView.nome
                )
            }
            .frame(width: fundo.width, height: fundo.height)
            .clipped()
            .offset(x: fundo.midX - caixa.width / 2, y: fundo.midY - caixa.height / 2)

            Image("caixaTeatro")
                .resizable()
                .frame(width: caixa.width, height: caixa.height)
        }
        .frame(width: caixa.width, height: caixa.height)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(Color("dourado"))
                .blur(radius: 24)
                .opacity(acesa ? 0.8 : 0)
        )
    }
}

#Preview("CaixaTeatroView") {
    @Previewable @State var acesa = true
    @Previewable @State var cortina: CGFloat = 1
    GeometryReader { geo in
        let medidas = MedidasCaixa(tela: geo.size)
        ZStack {
            (acesa ? Color("papel") : Color("fundoEscuro")).ignoresSafeArea()
            CaixaTeatroView(
                medidas: medidas,
                acesa: acesa,
                aberturaCortina: cortina,
                conteudo: AnyView(
                    CenarioView(
                        acesa: acesa,
                        progresso: 0.3,
                        mostrarPersonagens: true,
                        quadro: Quadro(tela: medidas.tela)
                    )
                )
            )
            .scaleEffect(2.5)

            VStack {
                Toggle("Vela acesa", isOn: $acesa)
                Slider(value: $cortina, in: 0...1) { Text("Cortina") }
            }
            .padding()
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
            .padding()
            .frame(maxHeight: .infinity, alignment: .top)
        }
    }
}
