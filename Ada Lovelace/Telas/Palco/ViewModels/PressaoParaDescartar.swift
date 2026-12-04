import SwiftUI

struct PressaoParaDescartar {
    let haptics: Haptics
    let derreter: ((Bool) -> Void)?
    let descartar: () -> Void
    let segurando: Binding<Bool>
    let duracao: TimeInterval

    var modoDerreter: Bool { derreter != nil }

    func tocar() {
        guard !modoDerreter else { return }
        haptics.tique()
        descartar()
    }

    func concluir() {
        guard !modoDerreter else { return }
        haptics.cancelarSegurar()
        segurando.wrappedValue = false
        descartar()
    }

    func pressionar(_ pressionando: Bool) {
        if let derreter {
            withAnimation(.easeOut(duration: 0.15)) { segurando.wrappedValue = pressionando }
            derreter(pressionando)
        } else if pressionando {
            haptics.iniciarSegurar(duracao: duracao)
            withAnimation(.linear(duration: duracao)) { segurando.wrappedValue = true }
        } else {
            haptics.cancelarSegurar()
            withAnimation(.easeOut(duration: 0.2)) { segurando.wrappedValue = false }
        }
    }
}
