//  Dicas.swift
//  Dicas do TipKit: ensinam a acender (pegar e riscar o fósforo), os gestos de pinça,
//  os jeitos de apagar a vela e como levar o alfinete até a vela (Personalização).
//  As regras definem quando cada dica faz sentido. A PalcoView exibe uma por vez.

import SwiftUI
import TipKit

// MAC: no Mac a pessoa usa mouse e trackpad, não o dedo na tela.
// Cada dica escolhe o texto e o ícone de acordo com o aparelho.
func textoDaDica(_ celular: LocalizedStringKey, mac: LocalizedStringKey) -> Text {
    #if os(macOS)
    Text(mac)
    #else
    Text(celular)
    #endif
}

func iconeDaDica(_ celular: String, mac: String) -> Image {
    #if os(macOS)
    Image(systemName: mac)
    #else
    Image(systemName: celular)
    #endif
}

// Vela apagada: dica de como pegar um fósforo
struct DicaPegarFosforo: Tip {
    // Ligado pela PalcoView: vela nova ou apagada, com a caixa de fósforos na tela
    @Parameter static var podePegar: Bool = false

    var title: Text { Text("Acenda a vela").font(ADAFont.font(for: .tipTitle)) }
    var message: Text? { textoDaDica("Toque na caixa de fósforos, no canto de baixo, para pegar um fósforo.",
                               mac: "Clique na caixa de fósforos, no canto de baixo, para pegar um fósforo.").font(ADAFont.font(for: .tipMessage)) }
    var image: Image? { iconeDaDica("hand.tap", mac: "cursorarrow.click") }
    var rules: [Rule] { #Rule(Self.$podePegar) { $0 } }
}

// Fósforo na mão: dica de como riscar
struct DicaRiscarFosforo: Tip {
    // Ligado pela PalcoView: o fósforo saiu da caixa e ainda não acendeu
    @Parameter static var fosforoNaMao: Bool = false

    var title: Text { Text("Risque o fósforo").font(ADAFont.font(for: .tipTitle)) }
    var message: Text? { Text("Arraste a cabeça do fósforo de lado, rápido, na lixa da caixinha. Depois leve a chama até o pavio.").font(ADAFont.font(for: .tipMessage)) }
    var image: Image? { iconeDaDica("hand.draw", mac: "cursorarrow.motionlines") }
    var rules: [Rule] { #Rule(Self.$fosforoNaMao) { $0 } }
}

// Dentro da caixa → teatro de sombras
struct DicaSairDaCaixa: Tip {
    // Ligado pela PalcoView: só dá para sair da caixa com a vela acesa ou apagada.
    @Parameter static var podeSair: Bool = false
    // Com o VoiceOver não dá para fazer pinça: a dica não aparece (o botão já se explica).
    @Parameter static var voiceOverLigado: Bool = false

    var title: Text { Text("Veja o teatro de sombras").font(ADAFont.font(for: .tipTitle)) }
    var message: Text? { textoDaDica("Toque no botão no canto de cima ou junte dois dedos na tela, como uma pinça, para ver o teatro de sombras.",
                               mac: "Clique no botão no canto de cima ou junte dois dedos no trackpad, como uma pinça, para ver o teatro de sombras.").font(ADAFont.font(for: .tipMessage)) }
    var image: Image? { Image(systemName: "hand.pinch") }
    var rules: [Rule] {
        #Rule(Self.$podeSair) { $0 }
        #Rule(Self.$voiceOverLigado) { !$0 }
    }
}

// Teatro de sombras → dentro da caixa
struct DicaEntrarNaCaixa: Tip {
    // Ligado pela PalcoView: só vale enquanto a pessoa está fora da caixa.
    @Parameter static var estaForaDaCaixa: Bool = false
    @Parameter static var voiceOverLigado: Bool = false

    var title: Text { Text("Volte para a vela").font(ADAFont.font(for: .tipTitle)) }
    var message: Text? { textoDaDica("Toque no botão no canto de cima ou afaste dois dedos na tela, como uma pinça, para voltar para a vela.",
                               mac: "Clique no botão no canto de cima ou afaste dois dedos no trackpad, como uma pinça, para voltar para a vela.").font(ADAFont.font(for: .tipMessage)) }
    var image: Image? { Image(systemName: "hand.pinch") }
    var rules: [Rule] {
        #Rule(Self.$estaForaDaCaixa) { $0 }
        #Rule(Self.$voiceOverLigado) { !$0 }
    }
}

// Quem apaga a vela do MESMO jeito 3 vezes seguidas ganha a dica de um jeito diferente
// (regra de negócio do TipKit). Quem decide a sugestão é a Sessao.
struct DicaOutroJeitoDeApagar: Tip {
    // 0 = nada a sugerir, 1 = tocar na chama, 2 = virar o aparelho de cabeça para baixo
    @Parameter static var sugestao: Int = 0
    // Só aparece com a vela acesa (é quando dá para experimentar)
    @Parameter static var velaAcesa: Bool = false

    var title: Text { Text("Outro jeito de apagar").font(ADAFont.font(for: .tipTitle)) }
    var message: Text? {
        // No Mac não tem "virar o aparelho": a sugestão é sempre clicar na chama
        (Self.sugestao == 2 ? Text("Vire o aparelho de cabeça para baixo e a chama apaga.")
                            : textoDaDica("Toque na chama para apagar a vela.", mac: "Clique na chama para apagar a vela."))
            .font(ADAFont.font(for: .tipMessage))
    }
    var image: Image? { Self.sugestao == 2 ? Image(systemName: "arrow.uturn.down") : iconeDaDica("hand.tap", mac: "cursorarrow.click") }
    var rules: [Rule] {
        #Rule(Self.$sugestao) { $0 != 0 }
        #Rule(Self.$velaAcesa) { $0 }
    }
}

// Quem acendeu a vela 2 vezes só tocando no fósforo (ele risca sozinho) ganha a dica de
// riscar à mão. Aparece na próxima vez que a caixa abrir, apontando o fósforo.
// Some quando a pessoa risca à mão. Com o VoiceOver não aparece (lá a caixa acende direto).
struct DicaRiscarOFosforo: Tip {
    static let acendeuPeloToque = Event(id: "acendeuPeloToque")
    @Parameter static var caixaAberta: Bool = false
    @Parameter static var voiceOverLigado: Bool = false

    var title: Text { Text("Outro jeito de acender").font(ADAFont.font(for: .tipTitle)) }
    var message: Text? { Text("Você também pode acender a vela riscando o palito na caixa e arrastando até o pavio.").font(ADAFont.font(for: .tipMessage)) }
    var image: Image? { iconeDaDica("hand.draw", mac: "cursorarrow.motionlines") }
    var rules: [Rule] {
        #Rule(Self.acendeuPeloToque) { $0.donations.count >= 2 }
        #Rule(Self.$caixaAberta) { $0 }
        #Rule(Self.$voiceOverLigado) { !$0 }
    }
}

// Personalização: quem toca algumas vezes nas almofadas ou nos alfinetes sem arrastar ganha a
// dica de arrastar o alfinete até a vela. Some quando um alfinete é espetado arrastando.
// Com o VoiceOver não aparece (as almofadas já têm as ações de inserir).
