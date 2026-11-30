import SwiftUI

struct CenaArte: View {
    var quadro: Quadro
    var mostrarPersonagens: Bool
    var sombra = false
    var congelado = false
    var luz: Movimento? = nil
    var camadaDaSombra: CamadaDaSombra? = nil
    var linhaDeCima: CGFloat? = nil

    static let andarDaSombra: CGFloat = 60
    static let giroDaSombra: Double = 0.05

    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30,
                                paused: reduzirMovimento || congelado || !mostrarPersonagens)) { contexto in
            let t = reduzirMovimento ? 0 : contexto.date.timeIntervalSinceReferenceDate
            let projetaMovimento = sombra && !reduzirMovimento
            let chama = projetaMovimento ? (luz?.anguloLento ?? 0) : 0
            FlorestaView(quadro: quadro, t: t, sombra: sombra, acesa: mostrarPersonagens,
                         camada: camadaDaSombra, linhaDeCima: linhaDeCima)
                .offset(x: projetaMovimento ? CamadaDaSombra.tremorHorizontal(em: t) : 0)
                .rotationEffect(.radians(-chama * Self.giroDaSombra), anchor: .bottom)
                .offset(x: -CGFloat(sin(chama)) * Self.andarDaSombra * quadro.escala)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

#Preview("CenaArte") {
    GeometryReader { geo in
        CenaArte(quadro: Quadro(tela: geo.size), mostrarPersonagens: true)
    }
    .ignoresSafeArea()
    .background(Color("fundoClaro"))
}

#Preview("CenaArte: sem personagens") {
    GeometryReader { geo in
        CenaArte(quadro: Quadro(tela: geo.size), mostrarPersonagens: false)
    }
    .ignoresSafeArea()
    .background(Color("fundoEscuro"))
}

#Preview("CenaArte: sombras") {
    GeometryReader { geo in
        CenaArte(quadro: Quadro(tela: geo.size), mostrarPersonagens: true, sombra: true)
            .opacity(0.7)
            .blur(radius: 2.5)
            .scaleEffect(1.15, anchor: .bottom)
    }
    .ignoresSafeArea()
    .background(Color("papel"))
}
