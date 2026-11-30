import SwiftUI

struct FonteDaFumacaDoFosforo {
    let motor: MotorDeFumaca
    let escala: CGFloat

    func mover(cabeca: CGPoint) {
        motor.escala = escala
        motor.mover(para: MedidasDoFosforo.pontaDaChama(cabeca: cabeca))
    }
}
