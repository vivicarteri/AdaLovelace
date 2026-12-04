import SwiftUI

@main struct AdaLovelaceApp: App {
    @StateObject private var sessao = SessaoVela.doApp
    #if os(iOS)
    @UIApplicationDelegateAdaptor(DelegadoDoApp.self) private var delegado
    #endif
    init() { InicializacaoApp.configurar() }

    var body: some Scene {
        #if os(macOS)
        Window("Candle Tales", id: VelaNoCanto.idDoApp) {
            RaizView()
                .environmentObject(sessao)
                .preferredColorScheme(.dark)
                .environment(\.font, ADAFont.font(for: .body))
                .modifier(MostrarVelaNoCanto(sessao: sessao))
                .frame(minWidth: 900, minHeight: 640)
                .clipped()
        }
        .defaultSize(width: 1100, height: 800)
        .windowResizability(.contentMinSize)
        .commands { ComandosDaVela() }

        Settings {
            ConfiguracoesView()
                .preferredColorScheme(.dark)
                .environment(\.font, .custom("ViaodaLibre-Regular", size: 15, relativeTo: .body))
        }
        #else
        WindowGroup {
            RaizView()
                .environmentObject(sessao)
                .preferredColorScheme(.dark)
                .environment(\.font, ADAFont.font(for: .body))
        }
        #endif
    }
}
