import SwiftUI

extension View {
    func rotorCamadasDePapel(_ camadas: [CamadaDescrita], in rotor: Namespace.ID) -> some View {
        accessibilityRotor("Camadas de papel") {
            ForEach(camadas) { camada in
                AccessibilityRotorEntry(Text(camada.titulo), id: camada.id, in: rotor)
            }
            AccessibilityRotorEntry(Text("Verificar estado da vela"), id: CamadasDaCenaAcessiveis.idDaVela, in: rotor)
        }
    }
}
