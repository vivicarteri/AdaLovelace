import SwiftUI
import TipKit

struct VelaEmEdicaoView: View {
    let modelo: AtelieViewModel
    let g: LayoutAtelie
    let rotorEnfeites: Namespace.ID
    let focoNaVela: AccessibilityFocusState<Bool>.Binding

    var body: some View {
        let alturaCheia = g.alturaCheia(modelo.rascunho.posicaoSlider)
        let espacoChama = GeometriaVela.espacoChama(largura: g.larguraVela)
        let movendo = modelo.arrastando?.tiradoDe?.id
        let tipo = modelo.arrastando?.tipo ?? .alfinete

        let altoDaVela = g.baseY - alturaCheia - 4
        let fimDoPrato = g.baseY + MedidasDoSuporte.desvioY(largura: g.larguraVela) + MedidasDoSuporte.altura(largura: g.larguraVela) / 2

        return ZStack {
            VelaView(alturaCheia: alturaCheia,
                     largura: g.larguraVela,
                     enfeites: modelo.rascunho.enfeites.filter { $0.id != movendo },
                     marcas: modelo.rascunho.marcas)
                .accessibilityHidden(true)
                .position(x: g.centroX, y: g.baseY - (alturaCheia + espacoChama) / 2)

            AlvoAcessivel()
                .frame(width: g.larguraVela * 2, height: max(44, fimDoPrato - altoDaVela))
                .position(x: g.centroX + MedidasDoSuporte.desvioX(largura: g.larguraVela), y: (altoDaVela + fimDoPrato) / 2)
                .allowsHitTesting(false)
                .accessibilityElement()
                .accessibilityLabel("Vela")
                .accessibilityValue("\(DescricaoDaDuracao.texto(minutos: modelo.rascunho.minutos)). \(modelo.rascunho.quantos(.alfinete)) alfinetes e \(modelo.rascunho.quantos(.penduricalho)) penduricalhos")
                .accessibilityHint(dicaDaVela)
                .accessibilityActions {
                    if let ultimo = modelo.rascunho.enfeites.last(where: { $0.tipo == tipo }) {
                        Button("Tirar o último \(tipo.nome)") { modelo.remover(ultimo) }
                    }
                }
                .accessibilityFocused(focoNaVela)

            SuporteView(largura: g.larguraVela)
                .position(x: g.centroX + MedidasDoSuporte.desvioX(largura: g.larguraVela),
                          y: g.baseY + MedidasDoSuporte.desvioY(largura: g.larguraVela))

            ForEach(modelo.rascunho.enfeites) { enfeite in
                let acima = MedidasDoEnfeite.acima(enfeite.tipo, estilo: enfeite.desenho, largura: g.larguraVela)
                let abaixo = MedidasDoEnfeite.abaixo(enfeite.tipo, estilo: enfeite.desenho, largura: g.larguraVela)
                let meio = GeometriaVela.meioDoEnfeite(enfeite.tipo, estilo: enfeite.desenho, lado: enfeite.lado,
                                                  altura: CGFloat(enfeite.altura) * alturaCheia,
                                                  largura: g.larguraVela, alturaCera: alturaCheia)
                let xDoToque = LayoutAtelie.meioDaParteVisivel(enfeite, meio: meio, alturaCheia: alturaCheia,
                                                      largura: g.larguraVela)
                Color.black.opacity(0.001)
                    .frame(width: 44, height: max(36, acima + abaixo))
                    .contentShape(Rectangle())
                    .cursorDeArraste()
                    .gesture(GestoDoAtelie(modelo: modelo, layout: g).arrasto(tipo: enfeite.tipo, tiradoDe: enfeite))
                    .accessibilityElement()
                    .accessibilityLabel(modelo.rotulo(enfeite))
                    .accessibilityAction(named: "Remover") { modelo.remover(enfeite) }
                    .accessibilityRotorEntry(id: enfeite.id, in: rotorEnfeites)
                    .position(x: g.centroX + xDoToque,
                              y: g.baseY - CGFloat(enfeite.altura) * alturaCheia + (abaixo - acima) / 2)
            }
        }
    }

    private var dicaDaVela: String {
        switch modelo.arrastando?.tipo {
        case .alfinete: "Use as ações das almofadas para inserir alfinetes, e o rotor Enfeites para visitar cada um"
        case .penduricalho: "Use as ações para inserir penduricalhos, e o rotor Enfeites para visitar cada um"
        case nil: ""
        }
    }
}
