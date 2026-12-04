import SwiftUI

struct FumacaDaVela: View {
    var desde: Date
    var largura: CGFloat
    var fonte: CGPoint = .zero
    var curta = false

    @State private var motor = MotorDeFumaca()
    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento

    var body: some View {
        let w = largura * 8, h = largura * 9
        Color.clear
            .frame(width: largura, height: largura * 2.2)
            .overlay(alignment: .bottom) {
                DesenhoDaFumaca(motor: motor)
                    .frame(width: w, height: h)
            }
            .task(id: desde) {
                EmissaoDeFumaca.preparar(motor: motor, desde: desde, largura: largura, fonte: fonte,
                                         tamanho: CGSize(width: w, height: h), curta: curta,
                                         reduzirMovimento: reduzirMovimento)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

#Preview("Em uso · Fumaça desenhada em Canvas") {
    @Previewable @State var desde = Date()
    VStack(spacing: 40) {
        FumacaDaVela(desde: desde, largura: 50)
        Button("Apagar de novo") { desde = .now }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color("fundoEscuro"))
}
