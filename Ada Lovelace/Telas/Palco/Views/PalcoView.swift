import SwiftUI

struct PalcoView: View {
    @State private var modelo: PalcoViewModel
    @ObservedObject private var sessao: SessaoVela
    @Namespace private var rotorDaCena
    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverLigado

    let abrirConfiguracoes: () -> Void

    init(sessao: SessaoVela, abrirConfiguracoes: @escaping () -> Void) {
        _modelo = State(initialValue: PalcoViewModel(sessao: sessao))
        self.sessao = sessao
        self.abrirConfiguracoes = abrirConfiguracoes
    }

    var body: some View {
        GeometryReader { geo in
            let g = LayoutPalco(geo: geo)
            let caixa = MedidasCaixa(tela: geo.size, margens: geo.safeAreaInsets)
            ZStack {
                CenaDoPalcoView(modelo: modelo, g: g, caixa: caixa, geo: geo, rotorDaCena: rotorDaCena)
                if !modelo.personalizando {
                    BarraDoPalcoView(modelo: modelo, abrirConfiguracoes: abrirConfiguracoes)
                        .opacity(modelo.mostrarBotoes ? 1 : 0)
                        .transition(.opacity)
                }
                CortinaView(fechada: modelo.cortinaTela)
            }
            .simultaneousGesture(GestoDeZoomDoPalco(aoTerminar: modelo.terminarGestoDeZoom).gesto)
            .allowsHitTesting(!modelo.trocandoCena)
            .accessibilityIgnoresInvertColors()
            .onChange(of: g.alturaDaChamaNaTela(caixa: caixa, margens: geo.safeAreaInsets,
                                                foraDaCaixa: sessao.foraDaCaixa,
                                                posicao: sessao.config.posicaoSlider,
                                                progresso: sessao.progresso),
                      initial: true) { _, altura in sessao.chamaMudouDeLugar(altura) }
            #if os(macOS)
            .focusedSceneValue(\.acoesDoMenu, modelo.acoesDoMenu(g))
            #endif
        }
        #if os(iOS)
        .defersSystemGestures(on: .bottom)
        #endif
        .onAppear(perform: modelo.prepararPalco)
        .onChange(of: reduzirMovimento, initial: true) { _, valor in modelo.reduzirMovimento = valor }
        .onChange(of: voiceOverLigado, initial: true) { _, valor in modelo.definirVoiceOver(valor) }
        .onChange(of: modelo.podeSairDaCaixa, initial: true) { modelo.atualizarDicas() }
        .onChange(of: sessao.foraDaCaixa, initial: true) { modelo.atualizarDicas() }
        .onChange(of: modelo.podeApagarNaCaixa, initial: true) { modelo.atualizarDicas() }
        .onChange(of: modelo.controleFosforo.foraDaGaveta, initial: true) { modelo.atualizarDicas() }
        .onDisappear(perform: modelo.recolherFosforo)
        .onChange(of: sessao.estado) { _, novo in modelo.atualizarPalco(novo) }
    }
}
