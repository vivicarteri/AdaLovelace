import SwiftUI
import TipKit

struct DicaSairDaCaixa: Tip {
    @Parameter static var podeSair: Bool = false
    @Parameter static var voiceOverLigado: Bool = false

    var title: Text { Text("Veja o teatro de sombras").font(ADAFont.font(for: .tipTitle)) }
    var message: Text? { Text("Toque no botão no canto de cima ou junte dois dedos na tela, como uma pinça, para ver o teatro de sombras.").font(ADAFont.font(for: .tipMessage)) }
    var image: Image? { Image(systemName: "hand.pinch") }
    var rules: [Rule] {
        #Rule(Self.$podeSair) { $0 }
        #Rule(Self.$voiceOverLigado) { !$0 }
    }
}

struct DicaEntrarNaCaixa: Tip {
    @Parameter static var estaForaDaCaixa: Bool = false
    @Parameter static var voiceOverLigado: Bool = false

    var title: Text { Text("Volte para a vela").font(ADAFont.font(for: .tipTitle)) }
    var message: Text? { Text("Toque no botão no canto de cima ou afaste dois dedos na tela, como uma pinça, para voltar para a vela.").font(ADAFont.font(for: .tipMessage)) }
    var image: Image? { Image(systemName: "hand.pinch") }
    var rules: [Rule] {
        #Rule(Self.$estaForaDaCaixa) { $0 }
        #Rule(Self.$voiceOverLigado) { !$0 }
    }
}

struct DicaOutroJeitoDeApagar: Tip {
    @Parameter static var sugestao: Int = 0
    @Parameter static var velaAcesa: Bool = false

    var title: Text { Text("Outro jeito de apagar").font(ADAFont.font(for: .tipTitle)) }
    var message: Text? {
        Text(Self.sugestao == 2 ? "Vire o aparelho de cabeça para baixo e a chama apaga."
                                : "Toque na chama para apagar a vela.")
            .font(ADAFont.font(for: .tipMessage))
    }
    var image: Image? { Image(systemName: Self.sugestao == 2 ? "arrow.uturn.down" : "hand.tap") }
    var rules: [Rule] {
        #Rule(Self.$sugestao) { $0 != 0 }
        #Rule(Self.$velaAcesa) { $0 }
    }
}

struct DicaRiscarOFosforo: Tip {
    static let acendeuPeloToque = Event(id: "acendeuPeloToque")
    @Parameter static var caixaAberta: Bool = false
    @Parameter static var voiceOverLigado: Bool = false

    var title: Text { Text("Outro jeito de acender").font(ADAFont.font(for: .tipTitle)) }
    var message: Text? { Text("Você também pode acender a vela riscando o palito na caixa e arrastando até o pavio.").font(ADAFont.font(for: .tipMessage)) }
    var image: Image? { Image(systemName: "hand.draw") }
    var rules: [Rule] {
        #Rule(Self.acendeuPeloToque) { $0.donations.count >= 2 }
        #Rule(Self.$caixaAberta) { $0 }
        #Rule(Self.$voiceOverLigado) { !$0 }
    }
}
