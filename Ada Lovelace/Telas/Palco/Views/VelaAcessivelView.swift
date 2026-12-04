import SwiftUI
import TipKit

struct VelaAcessivelView: View {
    let modelo: PalcoViewModel
    @EnvironmentObject private var sessao: SessaoVela
    let g: LayoutPalco
    let topoCera: CGFloat
    let espacoChama: CGFloat
    let rotorDaCena: Namespace.ID

    var body: some View {
        let estado = sessao.estado
        let alto = topoCera - espacoChama
        let baixo = g.baseY + MedidasDoSuporte.desvioY(largura: g.larguraVela) + MedidasDoSuporte.altura(largura: g.larguraVela) / 2

        let largura = g.larguraVela * 2
        let hint: String
        switch estado {
        case .acesa: hint = "Toque duas vezes para apagar"
        case .nova, .apagada: hint = "Toque duas vezes para acender"
        case .acabou: hint = ""
        }
        return AlvoAcessivel()
            .frame(width: largura, height: max(44, baixo - alto))
            .position(x: g.centroX + MedidasDoSuporte.desvioX(largura: g.larguraVela), y: (alto + baixo) / 2)
            .allowsHitTesting(false)
            .accessibilityElement()
            .accessibilityLabel("Vela")
            .accessibilityValue(sessao.estadoDaVela)
            .accessibilityHint(modelo.trocando ? "" : hint)
            .accessibilityAction { modelo.acaoPrincipalDaVela(g) }
            .accessibilityActions { atalhos(g) }
            .accessibilityRotorEntry(id: CamadasDaCenaAcessiveis.idDaVela, in: rotorDaCena)
            .accessibilitySortPriority(3)
            .accessibilityHidden(estado == .acabou && modelo.cortinaFechada)
    }

    @ViewBuilder
    private func atalhos(_ g: LayoutPalco) -> some View {
        if !modelo.trocando {
            switch sessao.estado {
            case .nova:
                Button("Acender vela") { modelo.acendimentoDaVela.acender(g) }
                Button("Personalizar vela") { modelo.abrirPersonalizacao() }
            case .acesa:
                Button("Apagar chama") { modelo.apagarTocandoNaChama() }
                Button(sessao.derretimentoAcelerado ? "Voltar ao ritmo normal da vela" : "Acelerar derretimento da vela") {
                    sessao.alternarDerretimentoAcelerado()
                }
            case .apagada:
                Button("Acender vela") { modelo.acendimentoDaVela.acender(g) }
                Button("Derreter a vela até o fim") { modelo.confirmarDerreter = true }
            case .acabou:
                EmptyView()
            }
        }
    }
}
