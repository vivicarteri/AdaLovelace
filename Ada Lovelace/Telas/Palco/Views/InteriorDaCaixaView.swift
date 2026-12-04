import SwiftUI

struct InteriorDaCaixaView: View {
    let modelo: PalcoViewModel
    @EnvironmentObject private var sessao: SessaoVela
    let g: LayoutPalco
    let rotorDaCena: Namespace.ID
    var miniatura = false

    var body: some View {
        let estado = sessao.estado
        let acesa = estado == .acesa && !modelo.trocando
        let alturaCheia = g.alturaCheia(sessao.config.posicaoSlider)
        let espacoChama = GeometriaVela.espacoChama(largura: g.larguraVela)
        let topoCera = g.baseY - alturaCheia * CGFloat(1 - sessao.progresso)
        let centroChama = GeometriaVela.centroDaChama(largura: g.larguraVela)
        let alvoChama = max(64, GeometriaVela.alturaDaChama(largura: g.larguraVela) * 0.9)

        return ZStack {
            CenarioView(acesa: acesa, progresso: sessao.progresso,
                        mostrarPersonagens: estado == .acesa || estado == .apagada, quadro: g.quadro,
                        linhaDeCima: MedidasBarraDoPalco.linhaDasEstrelas)
                .accessibilityHint(acesa ? "Use o rotor Camadas de papel para explorar a cena" : "")

            if !miniatura {
                CamadasDaCenaAcessiveis(camadas: camadasDoRotor, rotor: rotorDaCena)
            }

            CortinaLateralView(fechada: modelo.cortinaFechada)

            IluminacaoDoPalcoView(g: g, acesa: acesa, topoCera: topoCera, progresso: sessao.progresso)
            VelaNoPalcoView(modelo: modelo, g: g, acesa: acesa, alturaCheia: alturaCheia, espacoChama: espacoChama)

            if acesa && !miniatura {
                Color.clear
                    .frame(width: alvoChama, height: alvoChama)
                    .contentShape(Circle())
                    .position(x: g.centroX + centroChama.x, y: topoCera + centroChama.y)
                    .onTapGesture { modelo.apagarTocandoNaChama() }
                    .cursorDeClique(destaque: false)
                    .accessibilityHidden(true)
            }

            SuporteView(largura: g.larguraVela)
                .position(x: g.centroX + MedidasDoSuporte.desvioX(largura: g.larguraVela),
                          y: g.baseY + MedidasDoSuporte.desvioY(largura: g.larguraVela))

            if !miniatura {
                VelaAcessivelView(modelo: modelo, g: g, topoCera: topoCera, espacoChama: espacoChama, rotorDaCena: rotorDaCena)
            }

            if !miniatura {
                ControlesDoPalcoView(modelo: modelo, g: g)
                    .opacity(modelo.mostrarBotoes ? 1 : 0)

                DesenhoDaFumaca(motor: modelo.controleFosforo.fumaca)
                    .opacity(modelo.mostrarBotoes ? 1 : 0)

                if modelo.controleFosforo.foraDaGaveta {
                    FosforoNoPalcoView(
                        aceso: modelo.controleFosforo.etapa == .aceso,
                        cabeca: modelo.controleFosforo.cabeca,
                        aceitaArraste: !modelo.controleFosforo.acendendoSozinho,
                        fonteDaFumaca: FonteDaFumacaDoFosforo(motor: modelo.controleFosforo.fumaca, escala: g.larguraVela / 50),
                        aoArrastar: { modelo.acendimentoDaVela.arrastar($0, layout: g) },
                        aoSoltar: { modelo.acendimentoDaVela.soltar($0, layout: g) }
                    )
                    .opacity(modelo.mostrarBotoes ? 1 : 0)
                }

                if let dica = modelo.dicaAtual as? DicaRiscarOFosforo {
                    DicaDoFosforoView(dica: dica, g: g)
                        .opacity(modelo.mostrarBotoes ? 1 : 0)
                }
            }
        }
        .coordinateSpace(.named("palco"))
        .accessibilityElement(children: .contain)
        .rotorCamadasDePapel(miniatura ? [] : camadasDoRotor, in: rotorDaCena)
    }

    private var camadasDoRotor: [CamadaDescrita] {
        sessao.estado == .acesa ? DescricaoDaCena.camadas(sombra: false) : []
    }
}
