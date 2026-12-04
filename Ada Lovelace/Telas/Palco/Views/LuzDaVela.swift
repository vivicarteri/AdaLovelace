import SwiftUI

struct LuzDaVela: View {
    var chama: CGPoint
    var tela: CGSize
    var progresso: Double

    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 20, paused: reduzirMovimento)) { contexto in
            let luz = CalculoDaIluminacao.quadro(instante: contexto.date.timeIntervalSinceReferenceDate,
                                                  progresso: progresso, tela: tela, reduzirMovimento: reduzirMovimento)
            ZStack {
                RadialGradient(stops: [
                    .init(color: .clear, location: 0),
                    .init(color: .clear, location: 0.16),
                    .init(color: Color("sombraDoPalco").opacity(luz.escuro * 0.5), location: 0.55),
                    .init(color: Color("sombraDoPalco").opacity(luz.escuro), location: 1)
                ], center: .center, startRadius: 0, endRadius: luz.alcance)
                RadialGradient(colors: [Color("dourado").opacity(luz.calor), .clear],
                               center: .center, startRadius: 0, endRadius: luz.alcance * 0.45)
            }
            .frame(width: luz.lado, height: luz.lado)
            .position(chama)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
