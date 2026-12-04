import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct CortinaLateralView: View {
    var fechada: Bool
    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento

    static let nome = "cortinaLateral"
    static let descida: CGFloat = 0.05

    static let sobraNoMeio: CGFloat = 14
    static let inclinacaoDaBorda: CGFloat = 0.056

    static let proporcao: CGFloat = {
        // (No Mac, UIImage é o NSImage: veja Plataforma.swift)
        if let t = UIImage(named: nome)?.size, t.height > 0 { return t.width / t.height }
        return 0.7
    }()

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, alturaDaTela = geo.size.height
            let h = alturaDaTela * (1 + CortinaLateralView.descida)
            let folgaNaBorda: CGFloat = 12
            let precisa = (w / 2 + CortinaLateralView.sobraNoMeio + folgaNaBorda)
                / (1 - CortinaLateralView.inclinacaoDaBorda)
            let largura = max(precisa, h * CortinaLateralView.proporcao)
            let meio = w / 2
            let sobra = CortinaLateralView.sobraNoMeio + largura * CortinaLateralView.inclinacaoDaBorda
            let deslocamento = reduzirMovimento || fechada ? 0 : meio + sobra + 30

            ZStack {
                pano
                    .frame(width: largura, height: h, alignment: .bottomTrailing)
                    .clipped()
                    .position(x: meio + sobra - largura / 2 - deslocamento, y: h / 2)
                pano
                    .scaleEffect(x: -1, y: 1)
                    .frame(width: largura, height: h, alignment: .bottomLeading)
                    .clipped()
                    .position(x: meio - sobra + largura / 2 + deslocamento, y: h / 2)
            }
            .opacity(reduzirMovimento ? (fechada ? 1 : 0) : 1)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var pano: some View {
        if arteExiste(CortinaLateralView.nome) {
            Image(CortinaLateralView.nome)
                .resizable()
                .scaledToFill()
        } else {
            Color("cortina")
        }
    }
}

#Preview("Cortina lateral") {
    @Previewable @State var fechada = true
    ZStack {
        Color("fundoEscuro")
        CortinaLateralView(fechada: fechada)
        Button(fechada ? "Abrir" : "Fechar") {
            withAnimation(.easeInOut(duration: 1.6)) { fechada.toggle() }
        }
        .buttonStyle(.borderedProminent)
    }
}
