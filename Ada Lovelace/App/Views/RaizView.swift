import SwiftUI

struct RaizView: View {
    @EnvironmentObject private var sessao: SessaoVela
    @AppStorage(Chaves.somFosforoEChama) private var somFosforoEVela = true
    @AppStorage(Chaves.movimento) private var movimentoLigado = true
    @AppStorage(Chaves.apagarSoprando) private var apagarSoprando = true
    @Environment(\.scenePhase) private var scenePhase
    @State private var mostrarConfiguracoes = false

    var body: some View {
        PalcoView(sessao: sessao, abrirConfiguracoes: { mostrarConfiguracoes = true })
            .environment(\.font, .custom("ViaodaLibre-Regular", size: 17, relativeTo: .body))
            .sheet(isPresented: $mostrarConfiguracoes) {
                ConfiguracoesView()
            }
            .onChange(of: scenePhase, initial: true) { _, fase in sessao.mudouFase(fase) }
            .onChange(of: apagarSoprando) { _, _ in sessao.atualizarSopro() }
            .onChange(of: somFosforoEVela) { _, _ in sessao.atualizarAmbiente() }
            .onChange(of: movimentoLigado) { _, _ in sessao.atualizarMovimento() }
            .statusBarHidden(true)
    }
}

#Preview {
    RaizView()
        .environmentObject(SessaoVela())
}
