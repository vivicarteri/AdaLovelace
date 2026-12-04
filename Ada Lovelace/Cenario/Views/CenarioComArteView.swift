import SwiftUI

struct CenarioComArteView: View {
    let quadro: Quadro
    let acesa: Bool
    let progresso: Double
    let mostrarPersonagens: Bool
    let comFundo: Bool
    let linhaDeCima: CGFloat?

    var body: some View {
        ZStack {
            if comFundo {
                (acesa ? Color("fundoClaro") : Color("fundoEscuro"))
                    .ignoresSafeArea()
            }
            CenaArte(quadro: quadro, mostrarPersonagens: mostrarPersonagens, linhaDeCima: linhaDeCima)
            if comFundo {
                Color("noiteDoCenario")
                    .opacity(0.3 * progresso)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }
        }
        .animation(.easeInOut(duration: acesa ? 0.1 : 1.2), value: acesa)
        .animation(.easeInOut(duration: mostrarPersonagens ? 0.1 : 1.2), value: mostrarPersonagens)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(DescricaoDoCenario.texto(mostrarPersonagens: mostrarPersonagens, progresso: progresso))
    }
}
