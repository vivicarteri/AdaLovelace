import Foundation

enum ConfiguracoesViewModel {
    static func pedirReinicioDasDicas() {
        UserDefaults.standard.set(true, forKey: Chaves.resetarDicas)
    }

    #if DEBUG
    static func atualizarVelocidadeDoCenario() {
        RelogioDaHistoria.atualizarVelocidadeDeTeste()
    }
    #endif
}
