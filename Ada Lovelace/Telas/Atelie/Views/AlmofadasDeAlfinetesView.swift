import SwiftUI
import TipKit

struct AlmofadasDeAlfinetesView: View {
    let modelo: AtelieViewModel
    let g: LayoutAtelie
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverLigado

    var body: some View {
        let a = ArteAtelie.self
        let larguraArte = a.almofada1.width + a.vaoEntreAlmofadas + a.almofada2.width
        let alturaArte = a.almofada2.height + a.alturaDosAlfinetes
        let larguraComBandeja = arteExiste("bandejaPenduricalhos") ? max(larguraArte, a.bandeja.width) : larguraArte
        let f = min(1.4 * ArteVela.k * g.larguraVela / ArteVela.largura, g.tamanho.width * 0.94 / larguraComBandeja)
        let w = larguraArte * f, h = alturaArte * f
        let sobraDaBandeja = arteExiste("bandejaPenduricalhos")
            ? (a.bandeja.height - a.fundoDasAlmofadasNaBandeja) * f : 0
        let apoio = g.apoioDasAlmofadas - sobraDaBandeja
        let origem1 = CGPoint(x: 0, y: h - a.almofada1.height * f)
        let origem2 = CGPoint(x: (a.almofada1.width + a.vaoEntreAlmofadas) * f, y: h - a.almofada2.height * f)
        let naMao = modelo.arrastando?.tiradoDe == nil && modelo.arrastando?.tipo == .alfinete ? modelo.arrastando?.daCaixinha : nil

        let usaBandeja = arteExiste("bandejaPenduricalhos")
        let bandejaW = a.bandeja.width * f, bandejaH = a.bandeja.height * f
        let bandejaX = (w - bandejaW) / 2
        let bandejaY = h - (a.fundoDasAlmofadasNaBandeja * f)

        return ZStack(alignment: .topLeading) {
            if usaBandeja {
                Image("bandejaPenduricalhos").resizable()
                    .frame(width: bandejaW, height: bandejaH)
                    .offset(x: bandejaX, y: bandejaY)
                    .allowsHitTesting(false)
            }

            ForEach(a.vagas.indices, id: \.self) { i in
                if !modelo.vagasUsadas.contains(i) {
                    let vaga = a.vagas[i]
                    let origem = vaga.almofada == 0 ? origem1 : origem2
                    let desenho = MedidasDoEnfeite.desenhoDoAlfinete(vaga.estilo)
                    let tamanho = CGSize(width: desenho.tamanho.width * f, height: desenho.tamanho.height * f)
                    let ponta = CGPoint(x: desenho.ponta.x * f, y: desenho.ponta.y * f)
                    let angulo = (90 + vaga.giro) * .pi / 180
                    let pulando = modelo.alfinetePulando == i || modelo.almofadaPulando == vaga.almofada
                    let escondido = modelo.vagasVoltando[i] == false
                    let pulo = (pulando ? modelo.fatorDoPulinho * AtelieViewModel.alturaDoPulinho : 0)
                        + (escondido && !modelo.reduzirMovimento ? AtelieViewModel.distanciaDaEntrada : 0)
                    Image("alfinete\(vaga.estilo + 1)")
                        .resizable()
                        .frame(width: tamanho.width, height: tamanho.height)
                        .rotationEffect(.degrees(90 + vaga.giro),
                                        anchor: UnitPoint(x: ponta.x / tamanho.width, y: ponta.y / tamanho.height))
                        .offset(x: origem.x + vaga.ponto.x * f - ponta.x - pulo * cos(angulo),
                                y: origem.y + vaga.ponto.y * f - ponta.y - pulo * sin(angulo))
                        .opacity(naMao == i || escondido ? 0 : 1)
                        .transition(.opacity)
                }
            }

            Image("almofada1").resizable()
                .frame(width: a.almofada1.width * f, height: a.almofada1.height * f)
                .offset(x: origem1.x, y: origem1.y - modelo.puloDaAlmofada(0))
            Image("almofada2").resizable()
                .frame(width: a.almofada2.width * f, height: a.almofada2.height * f)
                .offset(x: origem2.x, y: origem2.y - modelo.puloDaAlmofada(1))

            if usaBandeja {
                Image("bandejaFrente").resizable()
                    .frame(width: a.bandejaFrente.width * f, height: a.bandejaFrente.height * f)
                    .offset(x: bandejaX + a.frenteX * f, y: bandejaY + a.frenteY * f)
                    .allowsHitTesting(false)
            }

            Color.black.opacity(0.001)
                .frame(width: w, height: h)
                .contentShape(Rectangle())
                .onTapGesture { modelo.contarToqueNasAlmofadas() }

            ForEach([0, 1], id: \.self) { almofada in
                let tamanho = almofada == 0 ? a.almofada1 : a.almofada2
                let origem = almofada == 0 ? origem1 : origem2
                Color.black.opacity(0.001)
                    .frame(width: tamanho.width * f, height: tamanho.height * f)
                    .contentShape(Rectangle())
                    .onTapGesture { modelo.pularAlmofada(almofada) }
                    .offset(x: origem.x, y: origem.y)
            }

            ForEach(a.vagas.indices, id: \.self) { i in
                if !modelo.vagasUsadas.contains(i) {
                    let vaga = a.vagas[i]
                    let origem = vaga.almofada == 0 ? origem1 : origem2
                    let desenho = MedidasDoEnfeite.desenhoDoAlfinete(vaga.estilo)
                    let comprimento = (desenho.ponta.x - a.meioDaCabeca) * f
                    let angulo = (90 + vaga.giro) * .pi / 180
                    let cabeca = CGPoint(x: origem.x + vaga.ponto.x * f - comprimento * cos(angulo),
                                         y: origem.y + vaga.ponto.y * f - comprimento * sin(angulo))
                    Color.black.opacity(0.001)
                        .frame(width: 40, height: 40)
                        .contentShape(Circle())
                        .cursorDeArraste()
                        .gesture(GestoDoAtelie(modelo: modelo, layout: g).arrasto(tipo: .alfinete, tiradoDe: nil, daCaixinha: i))
                        .simultaneousGesture(TapGesture().onEnded { modelo.pularAlfinete(i) })
                        .offset(x: cabeca.x - 20, y: cabeca.y - 20)
                }
            }
        }
        .accessibilityHidden(true)
        .overlay(alignment: .topLeading) {
            ForEach([0, 1], id: \.self) { almofada in
                let tamanho = almofada == 0 ? a.almofada1 : a.almofada2
                let origem = almofada == 0 ? origem1 : origem2
                AlvoAcessivel()
                    .frame(width: tamanho.width * f, height: (tamanho.height + a.alturaDosAlfinetes) * f)
                    .offset(x: origem.x, y: origem.y - a.alturaDosAlfinetes * f)
                    .allowsHitTesting(false)
                    .accessibilityElement()
                    .accessibilityLabel(modelo.rotuloDaAlmofada(almofada))
                    .accessibilityActions {
                        ForEach(ArteAtelie.estilos(daAlmofada: almofada).filter { modelo.sobram(estilo: $0) > 0 }, id: \.self) { estilo in
                            ForEach(LugarNaVela.allCases, id: \.self) { lugar in
                                Button("Inserir alfinete de \(DescricaoDoEnfeite.desenho(estilo)) \(lugar.texto)") {
                                    modelo.colocarPeloVoiceOver(.alfinete, lugar, g, estilo: estilo)
                                }
                            }
                        }
                    }
            }
        }
        .frame(width: w, height: h, alignment: .topLeading)
        .overlay(alignment: .top) {
            if let dica = modelo.dicas.currentTip as? DicaArrastarAlfinete, modelo.arrastando == nil, !voiceOverLigado {
                let largura = min(g.tamanho.width - 32, 360)
                TipView(dica)
                    .frame(width: largura)
                    .fixedSize(horizontal: false, vertical: true)
                    .alignmentGuide(.top) { $0[.bottom] + 4 }
            }
        }
        .offset(y: apoio - g.caixinhaY - h / 2)
        .animation(.easeInOut(duration: 0.25), value: modelo.vagasUsadas)
    }
}
