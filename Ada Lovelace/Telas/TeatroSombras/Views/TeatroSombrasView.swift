import SwiftUI

struct TeatroSombrasView: View {
    @EnvironmentObject private var sessao: SessaoVela
    @Namespace private var rotorDaCena

    private var camadasDoRotor: [CamadaDescrita] {
        sessao.estado == .acesa ? DescricaoDaCena.camadas(sombra: true) : []
    }
    var entrar: () -> Void
    var aberturaCaixa: CGFloat = 0
    var conteudoDaCaixa: AnyView? = nil
    var congelado = false
    var mostrarCamadas = true
    var margens = EdgeInsets()

    var body: some View {
        let acesa = sessao.estado == .acesa

        GeometryReader { geo in
            let caixa = MedidasCaixa(tela: geo.size, margens: margens)
            let luz = Projecao(posicao: sessao.config.posicaoSlider, progresso: sessao.progresso, caixa: caixa, tela: geo.size)
            ZStack {
                (acesa ? Color("paredeIluminada") : Color("fundoEscuro"))
                    .ignoresSafeArea()

                if acesa {
                    SombrasNaParede(geometria: geo, luz: luz, margens: margens, congelado: congelado,
                                    movimento: sessao.movimento)
                }

                VStack(spacing: 0) {
                    Image(MedidasBambinela.nome)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width,
                               height: MedidasBambinela.altura(largura: geo.size.width, altura: geo.size.height),
                               alignment: .bottom)
                        .clipped()
                    Spacer()
                }
                .ignoresSafeArea(edges: .top)
                .accessibilityHidden(true)
                BotaoDaCaixaView(caixa: caixa, acesa: acesa, aberturaCaixa: aberturaCaixa,
                                 conteudoDaCaixa: conteudoDaCaixa, entrar: entrar)

                if mostrarCamadas {
                    CamadasDaCenaAcessiveis(camadas: camadasDoRotor,
                                            estadoDaVela: sessao.descricaoDaVela,
                                            rotor: rotorDaCena)
                }
            }
        }
        .accessibilityElement(children: .contain)
        .rotorCamadasDePapel(mostrarCamadas ? camadasDoRotor : [], in: rotorDaCena)
        .accessibilityLabel(acesa ? "Teatro de sombras. As sombras da cena de papel aparecem na parede"
                                  : "Teatro de sombras, no escuro. A vela está apagada")
    }

}
