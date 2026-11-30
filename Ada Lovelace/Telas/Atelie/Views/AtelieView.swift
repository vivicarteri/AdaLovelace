import SwiftUI

struct AtelieView: View {
    @State private var modelo: AtelieViewModel
    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverLigado
    @AccessibilityFocusState private var focoNaVela: Bool
    @Namespace private var rotorEnfeites

    let fechar: () -> Void
    let confirmar: (VelaConfig) -> Void

    init(config: VelaConfig, haptics: Haptics, fechar: @escaping () -> Void, confirmar: @escaping (VelaConfig) -> Void) {
        _modelo = State(initialValue: AtelieViewModel(config: config, haptics: haptics))
        self.fechar = fechar
        self.confirmar = confirmar
    }

    var body: some View {
        GeometryReader { geo in
            let g = LayoutAtelie(tamanho: geo.size, margemDeBaixo: geo.safeAreaInsets.bottom)
            ZStack {
                FundoDoAtelieView()
                BarraDoAtelieView(modelo: modelo, fechar: fechar, confirmar: confirmar)
                VelaEmEdicaoView(modelo: modelo, g: g, rotorEnfeites: rotorEnfeites, focoNaVela: $focoNaVela)
                ControleDoTamanhoView(modelo: modelo, g: g)
                BandejaDeEnfeitesView(modelo: modelo, g: g)
                EnfeiteEmMovimentoView(modelo: modelo, g: g)
            }
            .coordinateSpace(.named("atelie"))
            .accessibilityIgnoresInvertColors()
            .accessibilityElement(children: .contain)
            .accessibilityRotor("Enfeites") {
                ForEach(modelo.rascunho.enfeites) { enfeite in
                    AccessibilityRotorEntry(Text(modelo.rotulo(enfeite)), id: enfeite.id, in: rotorEnfeites)
                }
            }
        }
        .task { await FocoNoAtelie.aguardar(reduzirMovimento: reduzirMovimento, foco: $focoNaVela) }
        .onChange(of: reduzirMovimento, initial: true) { _, valor in modelo.reduzirMovimento = valor }
        .onChange(of: voiceOverLigado, initial: true) { _, valor in modelo.definirVoiceOver(valor) }
    }
}
