import SwiftUI
import TipKit

struct ControleDoTamanhoView: View {
    let modelo: AtelieViewModel
    let g: LayoutAtelie

    var body: some View {
        let x = g.tamanho.width * 0.85
        let yMin = g.topoDaCera(0)
        let yMax = g.topoDaCera(1)
        let yAtual = g.topoDaCera(modelo.rascunho.posicaoSlider)
        let altura = yMin - yMax
        let folga: CGFloat = 24

        return ZStack {
            Path { p in
                p.move(to: CGPoint(x: g.centroX + g.larguraVela, y: yAtual))
                p.addLine(to: CGPoint(x: x - 18, y: yAtual))
            }
            .stroke(Color("papel").opacity(0.6), style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
            .allowsHitTesting(false)

            ZStack(alignment: .top) {
                Capsule()
                    .fill(Color("papel").opacity(0.6))
                    .frame(width: 6, height: altura)
                    .offset(y: folga)

                ForEach([30.0, 60.0, 120.0], id: \.self) { minutos in
                    let p = log(minutos / VelaConfig.minimoMinutos) / log(VelaConfig.maximoMinutos / VelaConfig.minimoMinutos)
                    Capsule()
                        .fill(Color("papel"))
                        .frame(width: 16, height: 3)
                        .offset(y: g.topoDaCera(p) - yMax + folga - 1.5)
                }

                Circle()
                    .fill(Color("dourado"))
                    .overlay(Circle().stroke(Color("tinta"), lineWidth: 2))
                    .frame(width: 30, height: 30)
                    .offset(y: yAtual - yMax + folga - 15)
            }
            .frame(width: 60, height: altura + folga * 2, alignment: .top)
            .contentShape(Rectangle())
            .cursorDeArraste()
            .gesture(GestoDoAtelie(modelo: modelo, layout: g).ajusteDeTamanho)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Duração da vela")
            .accessibilityValue(DescricaoDaDuracao.valorAcessivel(minutos: modelo.rascunho.minutos))
            .accessibilityInputLabels(["Duração da vela", "Tamanho da vela", "Duração", "Tempo da vela"])
            .accessibilityAdjustableAction(modelo.ajustarDuracao)
            .position(x: x, y: (yMin + yMax) / 2)
        }
    }
}
