import SwiftUI

struct FolhaDeCortina: View {
    var arte = "cortinaCaixa"

    var body: some View {
        if arte == CortinaLateralView.nome && arteExiste(arte) {
            Color.clear
                .overlay(alignment: .trailing) {
                    Image(arte)
                        .resizable()
                        .scaledToFill()
                }
                .clipped()
        } else {
            folhaProvisoria
        }
    }

    private var folhaProvisoria: some View {
        Arte("cortinaCaixa") {
            ZStack {
                Color("cortina")
                HStack(spacing: 0) {
                    ForEach(0..<3, id: \.self) { _ in
                        LinearGradient(
                            colors: [.black.opacity(0.3), .clear, .black.opacity(0.3)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    }
                }
            }
        }
    }
}
