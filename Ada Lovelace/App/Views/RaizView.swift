import SwiftUI

struct RaizView: View {
    @EnvironmentObject private var sessao: SessaoVela
    @AppStorage(Chaves.somFosforoEChama) private var somFosforoEVela = true
    @AppStorage(Chaves.movimento) private var movimentoLigado = true
    @AppStorage(Chaves.apagarSoprando) private var apagarSoprando = true
    @Environment(\.scenePhase) private var scenePhase
    @State private var mostrarConfiguracoes = false
    #if os(macOS)
    @Environment(\.openSettings) private var openSettings
    #endif

    var body: some View {
        PalcoView(sessao: sessao, abrirConfiguracoes: abrirConfiguracoes)
            .environment(\.font, .custom("ViaodaLibre-Regular", size: 17, relativeTo: .body))
            .sheet(isPresented: $mostrarConfiguracoes) {
                ConfiguracoesView()
            }
            .onChange(of: scenePhase, initial: true) { _, fase in sessao.mudouFase(fase) }
            .onChange(of: apagarSoprando) { _, _ in sessao.atualizarSopro() }
            .onChange(of: somFosforoEVela) { _, _ in sessao.atualizarAmbiente() }
            .onChange(of: movimentoLigado) { _, _ in sessao.atualizarMovimento() }
            #if os(iOS)
            .statusBarHidden(true)
            #endif
    }

    // MAC: no Mac a engrenagem abre a janela de Ajustes (a mesma do menu, ⌘,)
    private func abrirConfiguracoes() {
        #if os(macOS)
        openSettings()
        #else
        mostrarConfiguracoes = true
        #endif
    }
}

#Preview {
    RaizView()
        .environmentObject(SessaoVela())
}
