import SwiftUI
import TipKit

struct DicaArrastarAlfinete: Tip {
    static let tocouNasAlmofadas = Event(id: "tocouNasAlmofadas")
    @Parameter static var voiceOverLigado: Bool = false

    var title: Text { Text("Coloque na vela").font(ADAFont.font(for: .tipTitle)) }
    var message: Text? { Text("Segure um alfinete e arraste até a vela para espetar.").font(ADAFont.font(for: .tipMessage)) }
    var image: Image? { Image(systemName: "hand.draw") }
    var rules: [Rule] {
        #Rule(Self.tocouNasAlmofadas) { $0.donations.count >= 3 }
        #Rule(Self.$voiceOverLigado) { !$0 }
    }
}
