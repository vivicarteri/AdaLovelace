//  MyApp.swift
//  A porta de entrada do app.

import SwiftUI
import TipKit
import CoreText

#if os(macOS)
// ⚙️ MAC: menor tamanho da janela do app
enum MedidasDaJanelaMac {
    static let larguraMinima: CGFloat = 900
    static let alturaMinima: CGFloat = 640
}
#endif

extension Sessao {
    // A vela do app. Uma só, para o aparelho e para a TV mostrarem a mesma.
    static let doApp = Sessao()
}

@main struct MyApp: App {
    // A mesma vela no aparelho e na TV (AirPlay): veja TelaDaTV.swift
    @StateObject private var sessao = Sessao.doApp
    #if os(iOS)
    @UIApplicationDelegateAdaptor(DelegadoDoApp.self) private var delegado
    #endif
    init() {
        // Registra a fonte incluída em Recursos para poder experimentá-la nas telas.
        if let url = Bundle.main.url(forResource: "ViaodaLibre-Regular", withExtension: "ttf") {
            if !CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
                print("Não foi possível registrar ViaodaLibre-Regular.ttf")
            }
        }
        #if os(macOS)
        // Mac: o Info.plist (UIAppFonts) só carrega a IM Fell no iPhone e no iPad.
        // No Mac ela é registrada aqui, senão os textos e as dicas saem na fonte do sistema.
        if let url = Bundle.main.url(forResource: "IMFellEnglish-Regular", withExtension: "ttf") {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
        #endif

        // Liga o TipKit. SEM esta linha as dicas da pinça nunca aparecem.
        // .immediate = a dica aparece assim que o lugar dela entra na tela.
        // Para ver as dicas de novo durante o teste: Configurações → "Mostrar as dicas de novo".
        // "Mostrar as dicas de novo" (Configurações): o TipKit só deixa apagar o histórico
        // ANTES de ligar, então isso acontece aqui, na abertura seguinte do app.
        if UserDefaults.standard.bool(forKey: Chaves.resetarDicas) {
            try? Tips.resetDatastore()
            UserDefaults.standard.set(false, forKey: Chaves.resetarDicas)
        }
        try? Tips.configure([
            .displayFrequency(.immediate),
            .datastoreLocation(.applicationDefault)
        ])
    }

    var body: some Scene {
        #if os(macOS)
        // MAC: uma janela só para o app (assim "voltar para o app" traz ESSA janela,
        // em vez de abrir outra). A vela do canto é um painel do AppKit (VelaNoCanto.swift).
        Window("Candle Tales", id: VelaNoCanto.idDoApp) {
            ContentView()
                .environmentObject(sessao)
                .preferredColorScheme(.dark)
                .environment(\.font, ADAFont.font(for: .body))
                .modifier(MostrarVelaNoCanto(sessao: sessao))
                // A cena foi desenhada para telas deitadas (como o iPad): abaixo disso ela fica cortada
                .frame(minWidth: MedidasDaJanelaMac.larguraMinima, minHeight: MedidasDaJanelaMac.alturaMinima)
                // No Mac a barra de título conta como "margem" (como o entalhe do iPhone) e é
                // transparente: sem cortar aqui, o que a cena desenha na margem (o alto da caixa
                // do teatro) aparecia atrás da barra. Cortado, a barra fica lisa, como nos apps do Mac.
                .clipped()
        }
        .defaultSize(width: 1100, height: 800)
        .windowResizability(.contentMinSize)
        .commands { ComandosDaVela() }   // menu "Vela" com atalhos (MenuDoMac.swift)

        // Menu Candle Tales → Ajustes… (⌘,)
        Settings {
            ConfiguracoesView()
                .preferredColorScheme(.dark)
                .environment(\.font, .custom("ViaodaLibre-Regular", size: 15, relativeTo: .body))
        }
        #else
        WindowGroup {
            ContentView()
                .environmentObject(sessao)
                .preferredColorScheme(.dark)
                .environment(\.font, ADAFont.font(for: .body))
        }
        #endif
    }
}
