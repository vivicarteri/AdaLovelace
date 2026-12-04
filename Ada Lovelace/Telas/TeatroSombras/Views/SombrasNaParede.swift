import SwiftUI

struct SombrasNaParede: View {
    let geometria: GeometryProxy
    let luz: Projecao
    let margens: EdgeInsets
    let congelado: Bool
    let movimento: Movimento

    var body: some View {
        let w = geometria.size.width
        let h = geometria.size.height
        let fator = min(w, h) / 400

        RadialGradient(colors: [Color("dourado").opacity(0.14), .clear],
                       center: luz.ancora,
                       startRadius: 10, endRadius: h * 0.7)
            .ignoresSafeArea()

        ZStack {
            ForEach(CamadaDaSombra.allCases, id: \.self) { camada in
                CenaArte(quadro: Quadro(geo: geometria), mostrarPersonagens: true,
                         sombra: true, congelado: congelado, luz: movimento,
                         camadaDaSombra: camada,
                         linhaDeCima: luz.linhaDasEstrelas(camada, altura: h, margemSuperior: margens.top))
                    .blur(radius: camada.borrao * fator)
                    .scaleEffect(camada.escala, anchor: UnitPoint(x: 0.5, y: camada.ancoraY))
            }
        }
        .offset(y: luz.descida)
        .scaleEffect(x: luz.escalaX, y: luz.escalaY, anchor: luz.ancora)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
