import SwiftUI

struct CortinaView: View {
    var fechada: Bool
    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento

    var body: some View {
        GeometryReader { geo in
            let comprimento = TecidoDaCortina.comprimento(tela: geo.size.height)
            let tecido = TecidoDaCortina()
                .frame(width: geo.size.width, height: comprimento, alignment: .top)
                .clipped()

            Group {
                if reduzirMovimento {
                    tecido.opacity(fechada ? 1 : 0)
                } else {
                    tecido.offset(y: fechada ? 0 : -comprimento)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

private struct TecidoDaCortina: View {
    static let parteInteira: CGFloat = 2009.0 / 2348.0

    static func comprimento(tela altura: CGFloat) -> CGFloat {
        arteExiste("cortina") ? altura / parteInteira + 20 : altura + 60
    }

    var body: some View {
        if arteExiste("cortina") {
            GeometryReader { geo in
                Image("cortina").resizable().scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
            }
        } else {
            ZStack {
                Color("cortina")
                HStack(spacing: 0) {
                    ForEach(0..<8, id: \.self) { _ in
                        LinearGradient(colors: [.black.opacity(0.25), .clear, .black.opacity(0.25)],
                                       startPoint: .leading, endPoint: .trailing)
                    }
                }
            }
        }
    }
}

#Preview("CortinaView") {
    @Previewable @State var fechada = false
    ZStack {
        Color("fundoClaro").ignoresSafeArea()
        CortinaView(fechada: fechada)
        Button(fechada ? "Abrir cortina" : "Fechar cortina") {
            withAnimation(.easeInOut(duration: 1.6)) { fechada.toggle() }
        }
        .buttonStyle(.borderedProminent)
        .tint(Color("tinta"))
    }
}
