import SwiftUI

struct MedidasCaixa {
    let tela: CGSize
    var margens = EdgeInsets()

    private static let arteTamanho = CGSize(width: 724, height: 728)
    private static let arteAbertura = CGRect(x: 76, y: 256, width: 565, height: 381)
    private static let arteFundo = CGRect(x: 70, y: 140, width: 578, height: 500)

    private var escalaDaArte: CGFloat {
        min(tela.width * 0.36, 160) / MedidasCaixa.arteTamanho.width
    }

    var telaCheia: CGSize {
        CGSize(
            width: tela.width + margens.leading + margens.trailing,
            height: tela.height + margens.top + margens.bottom
        )
    }

    var abertura: CGSize {
        let f = escalaDaArte
        return CGSize(
            width: MedidasCaixa.arteAbertura.width * f,
            height: MedidasCaixa.arteAbertura.height * f
        )
    }

    var fundo: CGRect {
        let f = escalaDaArte
        let r = MedidasCaixa.arteFundo
        return CGRect(x: r.minX * f, y: r.minY * f, width: r.width * f, height: r.height * f)
    }

    var miniatura: CGSize {
        CGSize(width: telaCheia.width / zoomFinal, height: telaCheia.height / zoomFinal)
    }

    var alvoDaCamera: CGPoint {
        let c = centroDaAbertura
        return CGPoint(
            x: c.x + (margens.leading - margens.trailing) / 2 / zoomFinal,
            y: c.y + (margens.top - margens.bottom) / 2 / zoomFinal
        )
    }

    var caixa: CGSize {
        let f = escalaDaArte
        return CGSize(
            width: MedidasCaixa.arteTamanho.width * f,
            height: MedidasCaixa.arteTamanho.height * f
        )
    }

    var centro: CGPoint {
        CGPoint(x: tela.width / 2, y: tela.height - 18 - caixa.height / 2)
    }

    var centroDaAbertura: CGPoint {
        let f = escalaDaArte
        let r = MedidasCaixa.arteAbertura
        let t = MedidasCaixa.arteTamanho
        return CGPoint(
            x: centro.x + (r.midX - t.width / 2) * f,
            y: centro.y + (r.midY - t.height / 2) * f
        )
    }

    var zoomFinal: CGFloat {
        max(
            telaCheia.width / max(abertura.width, 1),
            telaCheia.height / max(abertura.height, 1)
        )
    }
}
