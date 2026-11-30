import SwiftUI

struct BotoesDeDerreter: View {
    var modoDerreter: Bool = true
    var confirmar: () -> Void

    var body: some View {
        Button(modoDerreter ? "Derreter até o fim" : "Vela nova", role: .destructive, action: confirmar)
        Button(modoDerreter ? "Continuar com a vela" : "Continuar com esta vela") {}
    }
}
