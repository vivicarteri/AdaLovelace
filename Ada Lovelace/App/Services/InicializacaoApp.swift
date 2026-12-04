import Foundation
import TipKit
import CoreText

enum InicializacaoApp {
    static func configurar() {
        if let url = Bundle.main.url(forResource: "ViaodaLibre-Regular", withExtension: "ttf") {
            if !CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) {
                print("Não foi possível registrar ViaodaLibre-Regular.ttf")
            }
        }

        #if os(macOS)
        if let url = Bundle.main.url(forResource: "IMFellEnglish-Regular", withExtension: "ttf") {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
        #endif

        if UserDefaults.standard.bool(forKey: Chaves.resetarDicas) {
            try? Tips.resetDatastore()
            UserDefaults.standard.set(false, forKey: Chaves.resetarDicas)
        }
        try? Tips.configure([
            .displayFrequency(.immediate),
            .datastoreLocation(.applicationDefault)
        ])
    }
}
