import SwiftUI

@main struct AdaLovelaceApp: App {
    @StateObject private var sessao = SessaoVela()
    init() { InicializacaoApp.configurar() }

    var body: some Scene {
        WindowGroup {
            RaizView()
                .environmentObject(sessao)
                .preferredColorScheme(.dark)
                .environment(\.font, ADAFont.font(for: .body))
        }
    }
}
