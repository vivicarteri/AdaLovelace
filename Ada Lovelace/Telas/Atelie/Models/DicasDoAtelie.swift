import SwiftUI
import TipKit

struct DicaArrastarAlfinete: Tip {
    static let tocouNasAlmofadas = Event(id: "tocouNasAlmofadas")
    @Parameter static var voiceOverLigado: Bool = false

    var title: Text { Text("Coloque na vela").font(ADAFont.font(for: .tipTitle)) }
    var message: Text? { textoDaDica("Segure um alfinete e arraste até a vela para espetar.",
                               mac: "Clique num alfinete e arraste até a vela para espetar.").font(ADAFont.font(for: .tipMessage)) }
    var image: Image? { iconeDaDica("hand.draw", mac: "cursorarrow.motionlines") }
    var rules: [Rule] {
        #Rule(Self.tocouNasAlmofadas) { $0.donations.count >= 3 }
        #Rule(Self.$voiceOverLigado) { !$0 }
    }
}
