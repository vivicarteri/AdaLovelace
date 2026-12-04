import SwiftUI

struct PecaAnimadaView: View {
    let peca: PecaAnimada
    var t: Double? = nil
    var fase: Double = 0
    var sombra = false

    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento

    var body: some View {
        GeometryReader { geo in
            if let t {
                QuadroDaPecaView(peca: peca, tamanho: geo.size, tempo: reduzirMovimento ? 0 : t + fase, sombra: sombra)
            } else {
                TimelineView(.animation(minimumInterval: 1 / peca.fps, paused: reduzirMovimento)) { contexto in
                    let agora = contexto.date.timeIntervalSinceReferenceDate + fase
                    QuadroDaPecaView(peca: peca, tamanho: geo.size, tempo: reduzirMovimento ? 0 : agora, sombra: sombra)
                }
            }
        }
        .aspectRatio(peca.peca.width / peca.peca.height, contentMode: .fit)
        .accessibilityHidden(true)
    }
}
#Preview("Lua e passarinho (cenário novo)") {
    HStack(spacing: 24) {
        PecaAnimadaView(peca: CenarioNovo.lua)
        PecaAnimadaView(peca: CenarioNovo.passarinho, fase: 0.7)
        PecaAnimadaView(peca: CenarioNovo.sol, fase: 1.3)
        PecaAnimadaView(peca: CenarioNovo.passarinho2, fase: 2.1)
    }
    .padding()
    .background(Color("fundoPreviaCenario"))
}
