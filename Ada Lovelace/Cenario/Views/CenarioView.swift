import SwiftUI

struct CenarioView: View {
    var acesa: Bool
    var progresso: Double
    var mostrarPersonagens: Bool
    var comFundo = true
    var quadro: Quadro? = nil
    var linhaDeCima: CGFloat? = nil

    var body: some View {
        if let quadro {
            CenarioComArteView(quadro: quadro, acesa: acesa, progresso: progresso,
                               mostrarPersonagens: mostrarPersonagens, comFundo: comFundo, linhaDeCima: linhaDeCima)
        } else {
            GeometryReader { geo in
                CenarioComArteView(quadro: Quadro(tela: geo.size), acesa: acesa, progresso: progresso,
                                   mostrarPersonagens: mostrarPersonagens, comFundo: comFundo, linhaDeCima: linhaDeCima)
            }
            .ignoresSafeArea()
        }
    }
}

#Preview("CenarioView: home (apagada)") {
    CenarioView(acesa: false, progresso: 0, mostrarPersonagens: false)
}

#Preview("CenarioView: vela acesa") {
    @Previewable @State var progresso = 0.0
    CenarioView(acesa: true, progresso: progresso, mostrarPersonagens: true)
        .overlay(alignment: .bottom) {
            Slider(value: $progresso, in: 0...1) { Text("Progresso da vela") }
                .padding()
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                .padding()
        }
}

#Preview("CenarioView: só as figuras") {
    CenarioView(acesa: true, progresso: 0.5, mostrarPersonagens: true, comFundo: false)
        .colorMultiply(.black)
        .opacity(0.7)
        .background(Color("papel"))
}
