import SwiftUI

struct DesenhoDaFumaca: View {
    let motor: MotorDeFumaca
    var cor = Color("fumaca")

    var body: some View {
        TimelineView(.animation(paused: !motor.emCena)) { contexto in
            Canvas { gc, _ in
                motor.avancar(ate: contexto.date.timeIntervalSinceReferenceDate)
                let u = motor.escala
                gc.drawLayer { camada in
                    camada.addFilter(.blur(radius: 3.5 * u))
                    TracadoDaFumaca(motor: motor, cor: cor).tracar(camada, larguraExtra: 2.4, opacidade: 0.3)
                }
                gc.drawLayer { camada in
                    camada.addFilter(.blur(radius: 0.9 * u))
                    TracadoDaFumaca(motor: motor, cor: cor).tracar(camada, larguraExtra: 1, opacidade: 0.8)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
