//  ContentView.swift
//  Raiz do app: abre direto no palco (home). Configurações abrem por cima, de qualquer tela.
//  (O onboarding saiu do fluxo. O arquivo OnboardingView.swift pode ser apagado.)

import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var sessao: Sessao
    @AppStorage(Chaves.somFosforoEChama) private var somFosforoEVela = true
    @AppStorage(Chaves.movimento) private var movimentoLigado = true
    @AppStorage(Chaves.apagarSoprando) private var apagarSoprando = true
    @Environment(\.scenePhase) private var scenePhase
    @State private var mostrarConfiguracoes = false
    #if os(macOS)
    @Environment(\.openSettings) private var openSettings
    #endif

    var body: some View {
        PalcoView(abrirConfiguracoes: abrirConfiguracoes)
            // relativeTo: o texto acompanha o tamanho de texto escolhido nos Ajustes (Dynamic Type)
            .environment(\.font, .custom("ViaodaLibre-Regular", size: 17, relativeTo: .body))
            .sheet(isPresented: $mostrarConfiguracoes) {
                ConfiguracoesView()
            }
            .onChange(of: scenePhase, initial: true) { _, fase in sessao.mudouFase(fase) }
            .onChange(of: apagarSoprando) { _, _ in sessao.atualizarSopro() }
            .onChange(of: somFosforoEVela) { _, _ in sessao.atualizarAmbiente() }   // o pavio queimando
            .onChange(of: movimentoLigado) { _, _ in sessao.atualizarMovimento() }
            // Sem relógio na tela: a pessoa sente o tempo pela vela, não pelos números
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
    ContentView()
        .environmentObject(Sessao())
}
