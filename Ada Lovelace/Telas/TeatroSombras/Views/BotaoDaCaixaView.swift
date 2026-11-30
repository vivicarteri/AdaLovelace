import SwiftUI

struct BotaoDaCaixaView: View {
    let caixa: MedidasCaixa
    let acesa: Bool
    let aberturaCaixa: CGFloat
    let conteudoDaCaixa: AnyView?
    let entrar: () -> Void

    var body: some View {
        Button(action: entrar) {
            CaixaTeatroView(medidas: caixa, acesa: acesa,
                            aberturaCortina: aberturaCaixa, conteudo: conteudoDaCaixa)
        }
        .buttonStyle(SemEfeitoAoTocar())
        .accessibilityLabel("Aproximar a caixa")
        .accessibilityHint("Volta para a vela dentro da caixa")
        .accessibilityInputLabels(["Aproximar a caixa", "Entrar na caixa", "Voltar para a vela", "Caixa de teatro"])
        .position(caixa.centro)
    }
}

private struct SemEfeitoAoTocar: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
    }
}
