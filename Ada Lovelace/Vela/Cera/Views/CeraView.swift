import SwiftUI

struct CeraView: View {
    var progresso: Double
    var acesa = false
    var escala: CGFloat = 1
    var fim: CGFloat = 760

    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento
    @State private var modelo = CeraViewModel()

    var body: some View {
        let q = QuadrosDaCera.indice(progresso: progresso)
        Image(QuadrosDaCera.nomes[q])
            .resizable()
            .background(alignment: .top) {
                if !modelo.escorridos.isEmpty {
                    GotasDeCeraView(escorridos: modelo.escorridos, escala: escala, fim: fim)
                }
            }
            .accessibilityHidden(true)
            .onAppear { modelo.preparar(quadro: q, fim: fim) }
            .onChange(of: fim) { _, novo in modelo.fimAtual = novo }
            .onChange(of: q) { anterior, novo in modelo.atualizarQuadro(anterior, novo, acesa: acesa, reduzirMovimento: reduzirMovimento) }
            .task(id: acesa && !reduzirMovimento) { await modelo.animarGotas(acesa: acesa, reduzirMovimento: reduzirMovimento) }
    }

}

#Preview("Em uso · Gotas desenhadas em Canvas") {
    @Previewable @State var progresso = 0.3
    VStack {
        VelaView(alturaCheia: 520, largura: 120, progresso: progresso, acesa: true)
        Slider(value: $progresso, in: 0...1) { Text("Progresso da vela") }
            .padding()
    }
    .background(Color("fundoEscuro"))
}
