import SwiftUI

enum EmissaoDeFumaca {
    static func preparar(motor: MotorDeFumaca, desde: Date, largura: CGFloat, fonte: CGPoint,
                         tamanho: CGSize, curta: Bool, reduzirMovimento: Bool) {
        guard Date().timeIntervalSince(desde) < 1 else { return }
        motor.escala = largura / 50
        motor.reduzirMovimento = reduzirMovimento
        motor.mover(para: CGPoint(x: tamanho.width / 2 + fonte.x, y: tamanho.height + fonte.y))
        if curta {
            motor.fiozinho()
        } else {
            motor.baforada(fio: 3, forcaDoFio: 0.6, intensidade: 0.8)
        }
    }
}
