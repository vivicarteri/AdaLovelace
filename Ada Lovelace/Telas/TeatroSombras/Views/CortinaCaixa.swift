import SwiftUI

struct CortinaCaixa: View {
    var abertura: CGFloat
    var sobra: CGFloat = 0
    var arte = "cortinaCaixa"

    static let descida: CGFloat = 0.05

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let passaDoMeio = arte == CortinaLateralView.nome
                ? h * CortinaLateralView.proporcao * CortinaLateralView.inclinacaoDaBorda + 1
                : 0
            let fechada = w / 2 + passaDoMeio
            let sobraValida = min(sobra, fechada)
            let metade = sobraValida + (fechada - sobraValida) * (1 - abertura)

            ZStack {
                FolhaDeCortina(arte: arte)
                    .frame(width: metade)
                    .frame(maxWidth: .infinity, alignment: .leading)
                FolhaDeCortina(arte: arte)
                    .frame(width: metade)
                    .scaleEffect(x: -1, y: 1)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .frame(height: h * (1 + CortinaCaixa.descida), alignment: .top)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

#Preview("CortinaCaixa") {
    @Previewable @State var abertura: CGFloat = 0.5
    VStack(spacing: 30) {
        ZStack {
            Color("fundoClaro")
            CortinaCaixa(abertura: abertura)
        }
        .frame(width: 200, height: 320)
        .clipped()
        .overlay(Rectangle().stroke(Color("tinta"), lineWidth: 2.5))
        Slider(value: $abertura, in: 0...1) { Text("Abertura") }
    }
    .padding(30)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color("fundoEscuro"))
}

#Preview("FolhaDeCortina", traits: .sizeThatFitsLayout) {
    FolhaDeCortina()
        .frame(width: 100, height: 240)
        .padding()
}
