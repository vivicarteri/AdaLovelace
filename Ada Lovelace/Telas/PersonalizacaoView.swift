//  PersonalizacaoView.swift
//  O ateliê: escolher o tamanho da vela (= tempo) e espetar alfinetes e penduricalhos.
//
//  Regras:
//  - Fechar: perde tudo o que mudou. Confirmar: salva e o modal desce para a home.
//  - Até 6 alfinetes (o limite é o que tem nas almofadas), para qualquer tamanho de vela.
//  - Sem abas: o slider do tamanho fica sempre ao lado
//    da vela e as almofadas com os alfinetes ficam sempre à mostra, embaixo.
//    Os penduricalhos saíram da tela, mas o código deles continua (VelaView/VelaConfig).
//  - Arrastar da caixinha até a vela. Se não encostar na vela, cai no pote, faz barulho e volta para a caixinha.
//  - Dá para tirar e reposicionar: fica um furinho onde ele estava.
//  - Slider exponencial de 10 a 180 minutos. Na tela não aparece nenhum número.

import SwiftUI
import Foundation
import TipKit

struct PersonalizacaoView: View {
    var haptics: Haptics
    var fechar: () -> Void
    var confirmar: (VelaConfig) -> Void

    @State private var rascunho: VelaConfig
    private let original: VelaConfig                 // como a vela estava ao entrar
    @State private var confirmarSaida = false        // "sair sem salvar?"


    // Enfeite sendo arrastado (da caixinha ou tirado da vela)
    private struct Arrastando {
        var tipo: TipoEnfeite
        var ponto: CGPoint          // onde o alfinete vai espetar
        var tiradoDe: Enfeite?      // se veio da vela
        var daCaixinha: Int? = nil  // qual peça da caixinha está na mão (a que a pessoa pegou)
        var estilo = 0              // qual desenho de alfinete (estrela, coração ou bolinha)
        var caindo = false
        var giro: Double = 0        // gira enquanto cai no chão (graus)
        var visivel = true          // com Reduzir movimento ele some no lugar em vez de cair
    }
    @State private var arrastando: Arrastando?

    // O alfinete da almofada que está dando o pulinho (o número é a vaga)
    @State private var alfinetePulando: Int?
    // ⚙️ Quanto o alfinete sobe no pulinho (pontos)
    private static let alturaDoPulinho: CGFloat = 8
    // A almofada que está dando o pulinho (0 ou 1): ela sobe metade e os alfinetes dela pulam junto
    @State private var almofadaPulando: Int?
    // ⚙️ Quanto a almofada sobe no pulinho (pontos)
    private static let alturaDoPulinhoDaAlmofada: CGFloat = alturaDoPulinho / 2

    // Alfinetes voltando para a almofada depois de cair no chão (o número é a vaga).
    // false = ainda escondido, afastado acima da vaga; true = deslizando para dentro.
    @State private var vagasVoltando: [Int: Bool] = [:]
    // ⚙️ De quanto acima da vaga o alfinete começa a entrar, ao longo da haste (pontos)
    private static let distanciaDaEntrada: CGFloat = 30
    // ⚙️ Quanto tempo ele leva para entrar (segundos)
    private static let duracaoDaEntrada: Double = 0.35

    // ⚙️ A queda no chão: quanto tempo leva, quanto passa da borda de baixo e quanto gira
    private static let duracaoDaQueda: Double = 0.55
    private static let alemDaBorda: CGFloat = 80
    private static let giroNaQueda: Double = 120

    // Dica "Coloque na vela", depois de alguns toques nas almofadas (Dicas.swift)
    @State private var dicas = TipGroup(.firstAvailable) { DicaArrastarAlfinete() }
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverLigado

    // A ordem das peças na caixinha (cada peça tem um número que não muda). Assim, quando uma sai,
    // as outras andam para fechar o buraco, com animação, em vez de sumir sempre a última.
    @State private var pecasNaCaixinha: [TipoEnfeite: [Int]] = [:]

    // Quais alfinetes já saíram das almofadas (o número é a vaga, veja ArteAtelie.vagas).
    // Cada alfinete tem o seu lugar: quando um sai, os outros não mudam de lugar.
    @State private var vagasUsadas: Set<Int>

    // Para o enfeite ficar visível acima do dedo
    private let acimaDoDedo: CGFloat = 36

    @Namespace private var rotorEnfeites   // VoiceOver: rotor "Enfeites"
    @AccessibilityFocusState private var focoNaVela: Bool
    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento

    init(config: VelaConfig, haptics: Haptics, fechar: @escaping () -> Void, confirmar: @escaping (VelaConfig) -> Void) {
        self.haptics = haptics
        self.fechar = fechar
        self.confirmar = confirmar
        _rascunho = State(initialValue: config)
        _vagasUsadas = State(initialValue: PersonalizacaoView.vagasOcupadas(por: config))
        original = config
    }

    var body: some View {
        GeometryReader { geo in
            let g = LayoutAtelie(tamanho: geo.size, margemDeBaixo: geo.safeAreaInsets.bottom)
            ZStack {
                fundo

                barraDeCima

                velaEmEdicao(g)

                // O slider do tamanho, sempre ao lado da vela
                slider(g)

                // As almofadas com os alfinetes, sempre à mostra
                caixinha(g)

                // Enfeite voando com o dedo (ou caindo no pote)
                if let arrastando {
                    EnfeiteView(tipo: arrastando.tipo,
                                lado: arrastando.ponto.x < g.centroX ? -1 : 1,
                                largura: g.larguraVela,
                                estilo: arrastando.estilo)
                        .rotationEffect(.degrees(arrastando.giro))
                        .opacity(arrastando.visivel ? 1 : 0)
                        // A linha do alfinete fica EXATAMENTE onde ele vai espetar (igual na vela).
                        // Antes a conta estava invertida: no penduricalho, o que ficava no ponto era a
                        // estrelinha, e ao soltar ele subia (não ficava onde a pessoa escolheu).
                        .position(x: arrastando.ponto.x,
                                  y: arrastando.ponto.y
                                     + EnfeiteView.alturaDoAlfinete(arrastando.tipo, estilo: arrastando.estilo, largura: g.larguraVela)
                                     - EnfeiteView.alturaDesenho(arrastando.tipo, estilo: arrastando.estilo, largura: g.larguraVela) / 2)
                        .allowsHitTesting(false)
                }
            }
            .coordinateSpace(.named("atelie"))
            // Smart Invert: o ateliê é arte de papel e madeira, não inverte
            .accessibilityIgnoresInvertColors()
            .accessibilityElement(children: .contain)
            // VoiceOver: pula de enfeite em enfeite espetado na vela
            .accessibilityRotor("Enfeites") {
                ForEach(rascunho.enfeites) { enfeite in
                    AccessibilityRotorEntry(Text(rotulo(enfeite)), id: enfeite.id, in: rotorEnfeites)
                }
            }
        }
        // Ao entrar, o VoiceOver começa na vela (antes ficava no lugar do toque anterior, no Confirmar).
        // Espera a cortina subir; com Reduzir movimento a tela só aparece, sem cortina.
        .task {
            if !reduzirMovimento { try? await Task.sleep(for: .seconds(1.6)) }
            focoNaVela = true
        }
        .onAppear { DicaArrastarAlfinete.voiceOverLigado = voiceOverLigado }
        .onChange(of: voiceOverLigado) { _, ligado in DicaArrastarAlfinete.voiceOverLigado = ligado }
    }

    private var dicaDaVela: String {
        switch arrastando?.tipo {
        case .alfinete: "Use as ações das almofadas para inserir alfinetes, e o rotor Enfeites para visitar cada um"
        case .penduricalho: "Use as ações para inserir penduricalhos, e o rotor Enfeites para visitar cada um"
        case nil: ""
        }
    }

    // MARK: Partes da tela

    // Fundo: estou num ateliê (mesa de madeira)
    // Fundo: a mesma cortina fechada (e o mesmo escuro) da tela da vela, porque a vela
    // ainda não foi acesa. Antes era a mesa de madeira do ateliê.
    private var fundo: some View {
        ZStack {
            Cores.fundoEscuro.ignoresSafeArea()
            CortinaLateralView(fechada: true)
            Color.black.opacity(MedidasDoPalco.escuroComVelaApagada)
                .ignoresSafeArea()
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var barraDeCima: some View {
        VStack {
            HStack {
                // Se a pessoa mudou alguma coisa, pergunta antes de jogar fora (dupla confirmação)
                BotaoRedondo(icone: "xmark", rotulo: "Fechar sem salvar", tamanho: 44,
                             comandosDeVoz: ["Fechar", "Cancelar", "Sair"]) {
                    if rascunho == original { fechar() } else { confirmarSaida = true }
                }
                .confirmationDialog("Sair sem salvar?", isPresented: $confirmarSaida, titleVisibility: .visible) {
                    Button("Descartar alterações", role: .destructive, action: fechar)
                    Button("Continuar editando", role: .cancel) {}
                } message: {
                    Text("As mudanças que você fez na vela vão se perder.")
                }
                Spacer()
                BotaoRedondo(icone: "checkmark", rotulo: "Confirmar", tamanho: 44,
                             comandosDeVoz: ["Salvar", "Pronto"]) {
                    haptics.tique()
                    confirmar(rascunho)
                }
            }
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    private func velaEmEdicao(_ g: LayoutAtelie) -> some View {
        let alturaCheia = g.alturaCheia(rascunho.posicaoSlider)
        let espacoChama = VelaView.espacoChama(largura: g.larguraVela)
        let movendo = arrastando?.tiradoDe?.id
        let tipo = arrastando?.tipo ?? .alfinete

        // VoiceOver: a moldura vai do alto da vela até o fim do prato, com a largura de 2 velas
        // (igual à home). Antes era a vista inteira da vela: 3 velas de largura mais o espaço da
        // chama, e a moldura quase pegava os alfinetes das almofadas.
        let altoDaVela = g.baseY - alturaCheia - 4
        let fimDoPrato = g.baseY + SuporteView.desvioY(largura: g.larguraVela) + SuporteView.altura(largura: g.larguraVela) / 2

        return ZStack {
            VelaView(alturaCheia: alturaCheia,
                     largura: g.larguraVela,
                     enfeites: rascunho.enfeites.filter { $0.id != movendo },
                     marcas: rascunho.marcas)
                .accessibilityHidden(true)   // quem fala é o alvo "vela + prato" logo abaixo
                // A vela muda de tamanho junto com o dedo (antes uma mola deixava a vela atrasada
                // em relação à bolinha)
                .position(x: g.centroX, y: g.baseY - (alturaCheia + espacoChama) / 2)

            AlvoAcessivel()
                .frame(width: g.larguraVela * 2, height: max(44, fimDoPrato - altoDaVela))
                .position(x: g.centroX + SuporteView.desvioX(largura: g.larguraVela), y: (altoDaVela + fimDoPrato) / 2)
                .allowsHitTesting(false)
                .accessibilityElement()
                .accessibilityLabel("Vela")
                .accessibilityValue("\(DescricaoDaDuracao.texto(minutos: rascunho.minutos)). \(rascunho.quantos(.alfinete)) alfinetes e \(rascunho.quantos(.penduricalho)) penduricalhos")
                .accessibilityHint(dicaDaVela)
                // Inserir fica nas almofadas (lá a pessoa escolhe o desenho); na vela, só tirar
                .accessibilityActions {
                    if let ultimo = rascunho.enfeites.last(where: { $0.tipo == tipo }) {
                        Button("Tirar o último \(tipo.nome)") { remover(ultimo) }
                    }
                }
                .accessibilityFocused($focoNaVela)

            SuporteView(largura: g.larguraVela)
                .position(x: g.centroX + SuporteView.desvioX(largura: g.larguraVela),
                          y: g.baseY + SuporteView.desvioY(largura: g.larguraVela))

            // Áreas de toque em cima de cada enfeite, para tirar e reposicionar.
            // Elas ficam em cima do DESENHO (o penduricalho pendura para baixo, então
            // a área acompanha a estrelinha em vez de ficar só na linha do alfinete).
            ForEach(rascunho.enfeites) { enfeite in
                let acima = EnfeiteView.acima(enfeite.tipo, estilo: enfeite.desenho, largura: g.larguraVela)
                let abaixo = EnfeiteView.abaixo(enfeite.tipo, estilo: enfeite.desenho, largura: g.larguraVela)
                // O enfeite fica espetado na borda da cera (que muda com a altura): a área de toque vai junto
                let meio = VelaView.meioDoEnfeite(enfeite.tipo, estilo: enfeite.desenho, lado: enfeite.lado,
                                                  altura: CGFloat(enfeite.altura) * alturaCheia,
                                                  largura: g.larguraVela, alturaCera: alturaCheia)
                let xDoToque = Self.meioDaParteVisivel(enfeite, meio: meio, alturaCheia: alturaCheia,
                                                      largura: g.larguraVela)
                // Quase transparente (e não .clear), para o VoiceOver enxergar o enfeite
                Color.black.opacity(0.001)
                    .frame(width: 44, height: max(36, acima + abaixo))
                    .contentShape(Rectangle())
                    .gesture(arrasto(tipo: enfeite.tipo, tiradoDe: enfeite, g))
                    // VoiceOver: cada enfeite é um item, com a ação de remover
                    .accessibilityElement()
                    .accessibilityLabel(rotulo(enfeite))
                    .accessibilityAction(named: "Remover") { remover(enfeite) }
                    .accessibilityRotorEntry(id: enfeite.id, in: rotorEnfeites)
                    .position(x: g.centroX + xDoToque,
                              y: g.baseY - CGFloat(enfeite.altura) * alturaCheia + (abaixo - acima) / 2)
            }
        }
    }

    // O alfinete fica atrás da vela: a área de toque (e a moldura do VoiceOver) fica no meio
    // da parte que aparece, entre a ponta de fora do desenho e a borda da cera. O penduricalho
    // fica na frente, então a área continua no meio do desenho.
    private static func meioDaParteVisivel(_ enfeite: Enfeite, meio: CGPoint, alturaCheia: CGFloat,
                                           largura: CGFloat) -> CGFloat {
        guard enfeite.tipo == .alfinete else { return meio.x }
        let tamanho = EnfeiteView.tamanho(.alfinete, estilo: enfeite.desenho, largura: largura)
        let borda = VelaView.bordaDaCera(lado: enfeite.lado, altura: CGFloat(enfeite.altura) * alturaCheia,
                                         largura: largura, alturaCera: alturaCheia)
        let pontaDeFora = enfeite.lado < 0 ? meio.x - tamanho.width / 2 : meio.x + tamanho.width / 2
        return (pontaDeFora + borda) / 2
    }

    // Slider vertical ao lado da vela. A bolinha fica na altura do topo da CERA
    // (o desenho da vela termina na ponta do pavio, que fica um pouco acima).
    private func slider(_ g: LayoutAtelie) -> some View {
        let x = g.tamanho.width * 0.85
        let yMin = g.topoDaCera(0)    // vela mais curta
        let yMax = g.topoDaCera(1)    // vela mais longa
        let yAtual = g.topoDaCera(rascunho.posicaoSlider)
        let altura = yMin - yMax
        let folga: CGFloat = 24                  // área de toque um pouco maior que o trilho

        return ZStack {
            // Linha tracejada ligando o topo da vela à bolinha (só enfeite, não recebe toque)
            Path { p in
                p.move(to: CGPoint(x: g.centroX + g.larguraVela, y: yAtual))
                p.addLine(to: CGPoint(x: x - 18, y: yAtual))
            }
            .stroke(Cores.papel.opacity(0.6), style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
            .allowsHitTesting(false)

            // O slider em si, numa área pequena ao lado da vela
            ZStack(alignment: .top) {
                Capsule()
                    .fill(Cores.papel.opacity(0.6))   // 0,6: contraste mínimo de 3:1 com a madeira
                    .frame(width: 6, height: altura)
                    .offset(y: folga)

                // Marcos sem números (meia hora, uma hora e duas horas)
                ForEach([30.0, 60.0, 120.0], id: \.self) { minutos in
                    let p = log(minutos / VelaConfig.minimoMinutos) / log(VelaConfig.maximoMinutos / VelaConfig.minimoMinutos)
                    Capsule()
                        .fill(Cores.papel)
                        .frame(width: 16, height: 3)
                        .offset(y: g.topoDaCera(p) - yMax + folga - 1.5)
                }

                Circle()
                    .fill(Cores.dourado)
                    .overlay(Circle().stroke(Cores.tinta, lineWidth: 2))
                    .frame(width: 30, height: 30)
                    .offset(y: yAtual - yMax + folga - 15)
            }
            .frame(width: 60, height: altura + folga * 2, alignment: .top)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0, coordinateSpace: .named("atelie"))
                    .onChanged { valor in
                        // Converte a altura do dedo (= topo da cera) em posição do slider (0 a 1)
                        let fracao = (g.baseY - valor.location.y + g.pavio) / g.alturaMaxima
                        mudarTamanho(Double((fracao - 0.35) / 0.65))
                    }
            )
            .accessibilityElement(children: .ignore)
            // Sem dica: o próprio VoiceOver já fala "ajustável, deslize para cima ou para baixo"
            .accessibilityLabel("Duração da vela")
            // Sem minutos, como na tela: a faixa e onde a vela está nela ("2 de 4, Duração curta")
            .accessibilityValue(DescricaoDaDuracao.valorAcessivel(minutos: rascunho.minutos))
            .accessibilityInputLabels(["Duração da vela", "Tamanho da vela", "Duração", "Tempo da vela"])
            // No VoiceOver cada deslize anda 5 minutos (antes andava 1/20 do slider, e o valor
            // muitas vezes não mudava). O arraste com o dedo continua com a conta de sempre.
            .accessibilityAdjustableAction { direcao in
                let passo = DescricaoDaDuracao.passoDoVoiceOver
                switch direcao {
                case .increment: mudarDuracao(rascunho.minutos + passo)
                case .decrement: mudarDuracao(rascunho.minutos - passo)
                @unknown default: break
                }
            }
            .position(x: x, y: (yMin + yMax) / 2)
        }
    }

    // Caixinha com os enfeites que sobram (o limite é o que tem nela)
    private func caixinha(_ g: LayoutAtelie) -> some View {
        let tipo: TipoEnfeite? = .alfinete
        let sobram = tipo.map { rascunho.sobram($0) } ?? 0
        let arrastandoDaCaixinha = arrastando != nil && arrastando?.tiradoDe == nil

        // AS ALMOFADAS: cada almofada é um item do VoiceOver, com as próprias ações
        if tipo == .alfinete && arteExiste("almofada1") {
            return AnyView(almofadas(g).position(x: g.centroX, y: g.caixinhaY))
        }

        return AnyView(ZStack {
            if tipo == .penduricalho && arteExiste("bandejaPenduricalhos") {
                bandeja(g, sobram: sobram)
            } else {
            Arte("caixinha") {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Cores.papel)
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Cores.tinta, lineWidth: 2))
            }
            .frame(width: g.caixinha.width, height: g.caixinha.height)

            if let tipo {
                let pecas = pecasVisiveis(tipo, sobram: sobram)
                HStack(spacing: 4) {
                    ForEach(pecas, id: \.self) { peca in
                        EnfeiteView(tipo: tipo, lado: -1, largura: g.larguraVela * 0.7,
                                    estilo: peca % Enfeite.quantosEstilos)
                            .rotationEffect(.degrees(tipo == .alfinete ? -60 : 0))
                            .frame(width: g.caixinha.width / 7, height: g.caixinha.height * 0.8)
                            .contentShape(Rectangle())
                            // A peça que a pessoa PEGOU some da caixinha (mas continua aqui para o gesto
                            // não parar); quando ela é espetada na vela, as outras andam para fechar o buraco
                            .opacity(arrastandoDaCaixinha && arrastando?.daCaixinha == peca ? 0 : 1)
                            .gesture(arrasto(tipo: tipo, tiradoDe: nil, daCaixinha: peca, g))
                            .transition(.opacity)
                    }
                }
                .frame(width: g.caixinha.width, alignment: .center)
            } else {
                Text("Arraste a bolinha para mudar o tamanho")
                    .adaFont(.smallNote)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.6)   // a caixinha tem altura fixa: o texto encolhe em vez de cortar
                    .foregroundStyle(Cores.tinta.opacity(0.7))
                    .padding(.horizontal)
            }
            }
        }
        .position(x: g.centroX, y: g.caixinhaY)
        // VoiceOver: a caixinha vira um item com as ações de inserir (o arraste não é obrigatório)
        .accessibilityElement(children: .ignore)
        .accessibilityHidden(tipo == nil)
        .accessibilityLabel(tipo == .penduricalho ? "Bandeja de penduricalhos" : "Almofadas de alfinetes")
        .accessibilityValue(textoDaCaixinha(sobram))
        .accessibilityActions {
            if let tipo {
                ForEach(LugarNaVela.allCases, id: \.self) { lugar in
                    Button("Inserir \(tipo.nome) \(lugar.texto)") { colocarPeloVoiceOver(tipo, lugar, g) }
                }
            }
        })
    }

    // AS ALMOFADAS: os alfinetes que sobram ficam espetados nelas.
    // Os alfinetes são desenhados ATRÁS da almofada: a ponta da agulha some dentro dela.
    private func almofadas(_ g: LayoutAtelie) -> some View {
        let a = ArteAtelie.self
        let larguraArte = a.almofada1.width + a.vaoEntreAlmofadas + a.almofada2.width
        let alturaArte = a.almofada2.height + a.alturaDosAlfinetes
        // Mesma escala do desenho da vela: os alfinetes da almofada ficam do tamanho dos que vão
        // para a vela, e a almofada fica do tamanho do desenho perto da vela
        // (antes elas eram esticadas para encher a caixinha e ficavam grandes demais).
        // ⚙️ 1,4: um pouco maiores que na escala da vela , sem passar da largura da tela
        let larguraComBandeja = arteExiste("bandejaPenduricalhos") ? max(larguraArte, a.bandeja.width) : larguraArte
        let f = min(1.4 * ArteVela.k * g.larguraVela / ArteVela.largura, g.tamanho.width * 0.94 / larguraComBandeja)
        let w = larguraArte * f, h = alturaArte * f
        // As almofadas ficam apoiadas lá embaixo, longe do prato da vela
        // (com a bandeja, a borda da frente dela é que fica no "apoio")
        let sobraDaBandeja = arteExiste("bandejaPenduricalhos")
            ? (a.bandeja.height - a.fundoDasAlmofadasNaBandeja) * f : 0
        let apoio = g.apoioDasAlmofadas - sobraDaBandeja
        let origem1 = CGPoint(x: 0, y: h - a.almofada1.height * f)
        let origem2 = CGPoint(x: (a.almofada1.width + a.vaoEntreAlmofadas) * f, y: h - a.almofada2.height * f)
        let naMao = arrastando?.tiradoDe == nil && arrastando?.tipo == .alfinete ? arrastando?.daCaixinha : nil

        // A bandeja fica atrás das almofadas (as almofadas apoiam dentro dela)
        let usaBandeja = arteExiste("bandejaPenduricalhos")
        let bandejaW = a.bandeja.width * f, bandejaH = a.bandeja.height * f
        let bandejaX = (w - bandejaW) / 2                          // centrada nas almofadas
        let bandejaY = h - (a.fundoDasAlmofadasNaBandeja * f)      // as almofadas "afundam" nela

        return ZStack(alignment: .topLeading) {
            // 0) A bandeja (atrás de tudo)
            if usaBandeja {
                Image("bandejaPenduricalhos").resizable()
                    .frame(width: bandejaW, height: bandejaH)
                    .offset(x: bandejaX, y: bandejaY)
                    .allowsHitTesting(false)
            }

            // 1) Os alfinetes (atrás)
            ForEach(a.vagas.indices, id: \.self) { i in
                if !vagasUsadas.contains(i) {
                    let vaga = a.vagas[i]
                    let origem = vaga.almofada == 0 ? origem1 : origem2
                    let desenho = EnfeiteView.desenhoDoAlfinete(vaga.estilo)
                    let tamanho = CGSize(width: desenho.tamanho.width * f, height: desenho.tamanho.height * f)
                    let ponta = CGPoint(x: desenho.ponta.x * f, y: desenho.ponta.y * f)
                    // No pulinho ele sobe ao longo da própria haste, da ponta para a cabeça.
                    // Pula quando é tocado ou quando a almofada dele é tocada.
                    let angulo = (90 + vaga.giro) * .pi / 180
                    let pulando = alfinetePulando == i || almofadaPulando == vaga.almofada
                    // Voltando do chão: começa escondido, afastado acima da vaga, e desliza para dentro
                    let escondido = vagasVoltando[i] == false
                    let pulo = (pulando ? fatorDoPulinho * Self.alturaDoPulinho : 0)
                        + (escondido && !reduzirMovimento ? Self.distanciaDaEntrada : 0)
                    Image("alfinete\(vaga.estilo + 1)")
                        .resizable()
                        .frame(width: tamanho.width, height: tamanho.height)
                        // Deitado ele aponta para a direita; girando 90° fica de cabeça para cima
                        .rotationEffect(.degrees(90 + vaga.giro),
                                        anchor: UnitPoint(x: ponta.x / tamanho.width, y: ponta.y / tamanho.height))
                        .offset(x: origem.x + vaga.ponto.x * f - ponta.x - pulo * cos(angulo),
                                y: origem.y + vaga.ponto.y * f - ponta.y - pulo * sin(angulo))
                        .opacity(naMao == i || escondido ? 0 : 1)
                        .transition(.opacity)
                }
            }

            // 2) As almofadas (na frente). A almofada tocada sobe um pouquinho.
            Image("almofada1").resizable()
                .frame(width: a.almofada1.width * f, height: a.almofada1.height * f)
                .offset(x: origem1.x, y: origem1.y - puloDaAlmofada(0))
            Image("almofada2").resizable()
                .frame(width: a.almofada2.width * f, height: a.almofada2.height * f)
                .offset(x: origem2.x, y: origem2.y - puloDaAlmofada(1))

            // 2b) A borda da frente da bandeja, por cima do pé das almofadas
            if usaBandeja {
                Image("bandejaFrente").resizable()
                    .frame(width: a.bandejaFrente.width * f, height: a.bandejaFrente.height * f)
                    .offset(x: bandejaX + a.frenteX * f, y: bandejaY + a.frenteY * f)
                    .allowsHitTesting(false)
            }

            // 2c) Um toque no resto das almofadas também conta para a dica de arrastar
            Color.black.opacity(0.001)
                .frame(width: w, height: h)
                .contentShape(Rectangle())
                .onTapGesture { contarToqueNasAlmofadas() }

            // 2d) Tocar numa almofada: ela e os alfinetes dela dão um pulinho.
            //     As áreas das cabeças (3) ficam por cima: tocar num alfinete pula só ele.
            ForEach([0, 1], id: \.self) { almofada in
                let tamanho = almofada == 0 ? a.almofada1 : a.almofada2
                let origem = almofada == 0 ? origem1 : origem2
                Color.black.opacity(0.001)
                    .frame(width: tamanho.width * f, height: tamanho.height * f)
                    .contentShape(Rectangle())
                    .onTapGesture { pularAlmofada(almofada) }
                    .offset(x: origem.x, y: origem.y)
            }

            // 3) Onde tocar para pegar cada alfinete: na cabeça dele
            ForEach(a.vagas.indices, id: \.self) { i in
                if !vagasUsadas.contains(i) {
                    let vaga = a.vagas[i]
                    let origem = vaga.almofada == 0 ? origem1 : origem2
                    let desenho = EnfeiteView.desenhoDoAlfinete(vaga.estilo)
                    let comprimento = (desenho.ponta.x - a.meioDaCabeca) * f
                    let angulo = (90 + vaga.giro) * .pi / 180
                    let cabeca = CGPoint(x: origem.x + vaga.ponto.x * f - comprimento * cos(angulo),
                                         y: origem.y + vaga.ponto.y * f - comprimento * sin(angulo))
                    Color.black.opacity(0.001)
                        .frame(width: 40, height: 40)
                        .contentShape(Circle())
                        .gesture(arrasto(tipo: .alfinete, tiradoDe: nil, daCaixinha: i, g))
                        // Um toque (sem arrastar): o pulinho, para mostrar que dá para pegar
                        .simultaneousGesture(TapGesture().onEnded { pularAlfinete(i) })
                        .offset(x: cabeca.x - 20, y: cabeca.y - 20)
                }
            }
        }
        // O desenho não fala: quem fala são as almofadas, logo abaixo
        .accessibilityHidden(true)
        .frame(width: w, height: h, alignment: .topLeading)
        // 4) VoiceOver: cada almofada é um item que envolve a almofada e os alfinetes dela.
        //    Sem "esquerda" e "direita": o que diferencia é o desenho dos alfinetes.
        //    Fica fora do ZStack (a bandeja deixa ele mais largo que as almofadas) e usa
        //    .position, porque o quadrado do VoiceOver não acompanha o .offset.
        .overlay {
            ZStack {
                ForEach([0, 1], id: \.self) { almofada in
                    let origem = almofada == 0 ? origem1 : origem2
                    let contorno = a.contornoDaAlmofada(almofada)
                    AlvoAcessivel()
                        .frame(width: contorno.width * f, height: contorno.height * f)
                        .position(x: origem.x + contorno.midX * f, y: origem.y + contorno.midY * f)
                        .allowsHitTesting(false)
                        .accessibilityElement()
                        .accessibilityLabel(rotuloDaAlmofada(almofada))
                        .accessibilityActions {
                            ForEach(ArteAtelie.estilos(daAlmofada: almofada).filter { sobram(estilo: $0) > 0 }, id: \.self) { estilo in
                                ForEach(LugarNaVela.allCases, id: \.self) { lugar in
                                    Button("Inserir alfinete de \(DescricaoDoEnfeite.desenho(estilo)) \(lugar.texto)") {
                                        colocarPeloVoiceOver(.alfinete, lugar, g, estilo: estilo)
                                    }
                                }
                            }
                        }
                }
            }
            .frame(width: w, height: h)
        }
        // A dica de arrastar fica logo acima das almofadas, com a ponta para baixo
        .overlay(alignment: .top) {
            if let dica = dicas.currentTip as? DicaArrastarAlfinete, arrastando == nil, !voiceOverLigado {
                let largura = min(g.tamanho.width - 32, 360)
                BalaoDeDica(dica: dica, pontaX: largura / 2, pontaEmCima: false)
                    .frame(width: largura)
                    .fixedSize(horizontal: false, vertical: true)
                    .alignmentGuide(.top) { $0[.bottom] + 4 }
            }
        }
        // (Esta vista fica centrada em caixinhaY: desce até a base das almofadas ficar no "apoio")
        .offset(y: apoio - g.caixinhaY - h / 2)
        .animation(.easeInOut(duration: 0.25), value: vagasUsadas)
    }

    // A BANDEJA com os penduricalhos que sobram. A parte da frente da bandeja
    // é desenhada de novo por cima, para eles ficarem DENTRO dela.
    private func bandeja(_ g: LayoutAtelie, sobram: Int) -> some View {
        let a = ArteAtelie.self
        let f = min(g.caixinha.width / a.bandeja.width, g.caixinha.height * 1.3 / a.bandeja.height)
        let w = a.bandeja.width * f, h = a.bandeja.height * f
        let pecas = pecasVisiveis(.penduricalho, sobram: sobram)
        let larguraDaPeca = g.larguraVela * 0.7
        let alturaDaPeca = EnfeiteView.alturaDesenho(.penduricalho, largura: larguraDaPeca)
        let fundoDaPeca = (a.frenteY + 6) * f            // a estrelinha encosta atrás da borda da frente
        let naMao = arrastando?.tiradoDe == nil && arrastando?.tipo == .penduricalho ? arrastando?.daCaixinha : nil

        return ZStack(alignment: .topLeading) {
            Image("bandejaPenduricalhos").resizable()
                .frame(width: w, height: h)

            HStack(spacing: 4) {
                ForEach(pecas, id: \.self) { peca in
                    EnfeiteView(tipo: .penduricalho, lado: -1, largura: larguraDaPeca)
                        .frame(width: w * 0.8 / CGFloat(VelaConfig.limitePorTipo), height: alturaDaPeca)
                        .contentShape(Rectangle())
                        .opacity(naMao == peca ? 0 : 1)
                        .gesture(arrasto(tipo: .penduricalho, tiradoDe: nil, daCaixinha: peca, g))
                        .transition(.opacity)
                }
            }
            .frame(width: w, height: alturaDaPeca)
            .offset(y: fundoDaPeca - alturaDaPeca)

            Image("bandejaFrente").resizable()
                .frame(width: a.bandejaFrente.width * f, height: a.bandejaFrente.height * f)
                .offset(x: a.frenteX * f, y: a.frenteY * f)
                .allowsHitTesting(false)
        }
        .frame(width: w, height: h, alignment: .topLeading)
        .offset(y: (g.caixinha.height - h) / 2)
    }

    // MARK: Arrastar e soltar

    // As peças que estão na caixinha agora, na ordem (sempre "sobram" peças)
    private func pecasVisiveis(_ tipo: TipoEnfeite, sobram: Int) -> [Int] {
        var pecas = pecasNaCaixinha[tipo] ?? Array(0..<VelaConfig.limitePorTipo)
        if pecas.count > sobram { pecas = Array(pecas.prefix(sobram)) }
        var proxima = (pecas.max() ?? -1) + 1
        while pecas.count < sobram { pecas.append(proxima); proxima += 1 }
        return pecas
    }

    private func arrasto(tipo: TipoEnfeite, tiradoDe: Enfeite?, daCaixinha: Int? = nil, _ g: LayoutAtelie) -> some Gesture {
        DragGesture(minimumDistance: 2, coordinateSpace: .named("atelie"))
            .onChanged { valor in
                let ponto = CGPoint(x: valor.location.x, y: valor.location.y - acimaDoDedo)
                if arrastando == nil {
                    arrastando = Arrastando(tipo: tipo, ponto: ponto, tiradoDe: tiradoDe, daCaixinha: daCaixinha,
                                            estilo: tiradoDe?.desenho ?? PersonalizacaoView.estiloDaPeca(tipo, daCaixinha))
                } else if arrastando?.caindo == false {
                    arrastando?.ponto = ponto
                }
            }
            .onEnded { _ in soltar(g) }
    }

    private func soltar(_ g: LayoutAtelie) {
        guard var item = arrastando, !item.caindo else { return }
        var nova = rascunho
        let alturaCheia = g.alturaCheia(nova.posicaoSlider)

        // Se veio da vela, sai de lá e deixa um furinho
        if let antigo = item.tiradoDe {
            nova.enfeites.removeAll { $0.id == antigo.id }
        }

        let encostou = abs(item.ponto.x - g.centroX) <= g.larguraVela * 0.5 + 24
            && item.ponto.y >= g.baseY - alturaCheia - 6
            && item.ponto.y <= g.baseY
        let altura = Double((g.baseY - item.ponto.y) / alturaCheia)
        let lado: Double = item.ponto.x < g.centroX ? -1 : 1

        // Se soltou em cima de outro enfeite, o app empurra um pouquinho para cima
        // ou para baixo. Só devolve nil quando não tem mesmo onde caber.
        let tamanho = TamanhoEnfeite.daVela(largura: g.larguraVela, alturaCheia: alturaCheia)
        // Só empurra um pouquinho (mais ou menos o tamanho de duas cabeças de alfinete)
        let empurraoMaximo = 2.5 * (tamanho.acima(item.tipo) + tamanho.abaixo(item.tipo))
        let lugar = encostou ? nova.acomodar(item.tipo, altura: altura, lado: lado, tamanho: tamanho,
                                             distanciaMaxima: empurraoMaximo) : nil

        if let lugar {
            // Se saiu do lugar de antes, fica o furinho na cera
            if let antigo = item.tiradoDe,
               abs(antigo.altura - lugar) > 0.02 || (antigo.lado < 0) != (lado < 0) {
                nova.marcas.append(Marca(altura: antigo.altura, lado: antigo.lado))
            }
            nova.enfeites.append(Enfeite(tipo: item.tipo, altura: lugar, lado: lado, estilo: item.estilo))
            // O alfinete pego da almofada deixa a vaga dele vazia (os outros não saem do lugar)
            if item.tipo == .alfinete, let vaga = item.daCaixinha {
                vagasUsadas.insert(vaga)
                rascunho = nova
            } else if let peca = item.daCaixinha {
            // A peça pega sai da caixinha e as outras deslizam para o lugar dela
                let antes = pecasVisiveis(item.tipo, sobram: rascunho.sobram(item.tipo))
                withAnimation(.spring(duration: 0.35)) {
                    pecasNaCaixinha[item.tipo] = antes.filter { $0 != peca }
                    rascunho = nova
                }
            } else {
                rascunho = nova
            }
            arrastando = nil
            haptics.tique()
            // Aprendeu a arrastar até a vela: a dica não aparece mais
            if item.tipo == .alfinete { DicaArrastarAlfinete().invalidate(reason: .actionPerformed) }
            // O app empurrou o enfeite para não ficar em cima de outro
            if abs(lugar - altura) > 0.02 {
                anunciar("Objeto reorganizado para evitar sobreposição")
            }
        } else {
            // Não encostou (ou não cabe ali): cai no chão, passa da borda de baixo da tela
            // e depois entra de volta na almofada, em pé.
            var semAnimacao = Transaction()
            semAnimacao.disablesAnimations = true
            var vagaDeVolta: Int?
            // A vaga fica escondida desde já, para o alfinete não aparecer na almofada antes da hora
            withTransaction(semAnimacao) {
                if let antigo = item.tiradoDe {
                    nova.marcas.append(Marca(altura: antigo.altura, lado: antigo.lado))
                    if antigo.tipo == .alfinete, let vaga = vagaQueVaiVoltar(antigo.desenho) {
                        vagaDeVolta = vaga
                        vagasVoltando[vaga] = false
                        vagasUsadas.remove(vaga)
                    }
                } else if item.tipo == .alfinete, let vaga = item.daCaixinha, arteExiste("almofada1") {
                    vagaDeVolta = vaga
                    vagasVoltando[vaga] = false
                }
            }
            rascunho = nova
            item.caindo = true
            arrastando = item
            let duracao: Double
            let ateABorda: Double   // quando a batida toca (segundos depois de soltar)
            if reduzirMovimento {
                // Sem cair nem girar: só some no lugar, e a batida toca quando ele termina de sumir
                duracao = 0.25
                ateABorda = duracao
                withAnimation(.easeOut(duration: duracao)) { arrastando?.visivel = false }
            } else {
                // Cai acelerando, girando para o lado em que estava virado, até sumir lá embaixo
                duracao = Self.duracaoDaQueda
                let lado: Double = item.ponto.x < g.centroX ? -1 : 1
                let fim = g.tamanho.height + Self.alemDaBorda
                // A batida toca quando o meio do desenho chega à borda de baixo da tela
                let meio = EnfeiteView.alturaDoAlfinete(item.tipo, estilo: item.estilo, largura: g.larguraVela)
                    - EnfeiteView.alturaDesenho(item.tipo, estilo: item.estilo, largura: g.larguraVela) / 2
                let caminho = Double((g.fundoDaTela - meio - item.ponto.y) / max(1, fim - item.ponto.y))
                ateABorda = duracao * Self.tempoNaCurvaEaseIn(paraCaminho: caminho)
                withAnimation(.easeIn(duration: duracao)) {
                    arrastando?.ponto = CGPoint(x: item.ponto.x, y: fim)
                    arrastando?.giro = lado * Self.giroNaQueda
                }
            }
            haptics.caiuNoPote(depois: ateABorda)
            anunciar("Objeto retornado à caixinha")
            Task {
                try? await Task.sleep(for: .seconds(duracao))
                arrastando = nil
                guard let vaga = vagaDeVolta else { return }
                try? await Task.sleep(for: .seconds(0.1))
                // Aparece acima da vaga e desliza para dentro da almofada, no ângulo dela
                withAnimation(.easeOut(duration: Self.duracaoDaEntrada)) { vagasVoltando[vaga] = true }
                try? await Task.sleep(for: .seconds(Self.duracaoDaEntrada))
                haptics.tique()
                vagasVoltando[vaga] = nil   // já está no lugar: nada muda na tela
            }
        }
    }

    // Em que fração do tempo a curva do .easeIn chega a esta fração do caminho.
    // UnitCurve.easeIn é a mesma curva do Animation.easeIn.
    private static func tempoNaCurvaEaseIn(paraCaminho fracao: Double) -> Double {
        let alvo = max(0, min(1, fracao))
        var baixo = 0.0, alto = 1.0
        for _ in 0..<30 {
            let meio = (baixo + alto) / 2
            if UnitCurve.easeIn.value(at: meio) < alvo { baixo = meio } else { alto = meio }
        }
        return (baixo + alto) / 2
    }

    // MARK: Pulinho e dica de arrastar

    // Com Reduzir movimento os pulinhos ficam com metade da altura (e voltam sem mola)
    private var fatorDoPulinho: CGFloat { reduzirMovimento ? 0.5 : 1 }
    private var voltaDoPulinho: Animation {
        reduzirMovimento ? .easeIn(duration: 0.12) : .spring(duration: 0.35, bounce: 0.5)
    }

    private func puloDaAlmofada(_ almofada: Int) -> CGFloat {
        almofadaPulando == almofada ? fatorDoPulinho * Self.alturaDoPulinhoDaAlmofada : 0
    }

    // O alfinete sobe um pouquinho e volta
    private func pularAlfinete(_ vaga: Int) {
        contarToqueNasAlmofadas()
        withAnimation(.easeOut(duration: 0.12)) { alfinetePulando = vaga }
        Task {
            try? await Task.sleep(for: .seconds(0.12))
            guard alfinetePulando == vaga else { return }
            withAnimation(voltaDoPulinho) { alfinetePulando = nil }
        }
    }

    // A almofada sobe um pouquinho (metade do alfinete) e os alfinetes dela pulam junto
    private func pularAlmofada(_ almofada: Int) {
        contarToqueNasAlmofadas()
        withAnimation(.easeOut(duration: 0.12)) { almofadaPulando = almofada }
        Task {
            try? await Task.sleep(for: .seconds(0.12))
            guard almofadaPulando == almofada else { return }
            withAnimation(voltaDoPulinho) { almofadaPulando = nil }
        }
    }

    // Cada toque nas almofadas ou nos alfinetes conta para a dica "Coloque na vela"
    private func contarToqueNasAlmofadas() {
        Task { await DicaArrastarAlfinete.tocouNasAlmofadas.donate() }
    }

    // MARK: Ajudantes

    private func mudarTamanho(_ nova: Double) {
        let antes = rascunho.minutos
        rascunho.posicaoSlider = max(0, min(1, nova))
        if rascunho.minutos != antes { haptics.tique() }

        // Se a vela ficou menor, os enfeites continuam na mesma altura relativa (não precisa mexer)
    }

    private func mudarDuracao(_ minutos: Int) {
        let limitado = min(max(minutos, Int(VelaConfig.minimoMinutos)), Int(VelaConfig.maximoMinutos))
        mudarTamanho(DescricaoDaDuracao.posicao(paraMinutos: limitado))
    }

    // VoiceOver e Controle por Voz: coloca o enfeite perto do lugar pedido (topo, metade ou base).
    // Tenta os dois lados da vela e fica com o lugar livre mais perto do pedido.
    // estilo: o desenho do alfinete pedido na almofada (nil = o da primeira vaga livre)
    private func colocarPeloVoiceOver(_ tipo: TipoEnfeite, _ lugar: LugarNaVela, _ g: LayoutAtelie, estilo pedido: Int? = nil) {
        guard rascunho.sobram(tipo) > 0 else {
            anunciar("Não sobrou nenhum \(tipo.nome) na caixinha")
            return
        }
        if let pedido, tipo == .alfinete, sobram(estilo: pedido) == 0 {
            anunciar("Não sobrou nenhum alfinete de \(DescricaoDoEnfeite.desenho(pedido)) na almofada")
            return
        }
        let alturaCheia = g.alturaCheia(rascunho.posicaoSlider)
        let tamanho = TamanhoEnfeite.daVela(largura: g.larguraVela, alturaCheia: alturaCheia)

        // Em caso de empate, o lado que tem menos coisa, para a vela ficar equilibrada
        let naEsquerda = rascunho.enfeites.filter { $0.lado < 0 }.count
        let naDireita = rascunho.enfeites.count - naEsquerda
        let lados: [Double] = naEsquerda <= naDireita ? [-1, 1] : [1, -1]

        var escolhido: (altura: Double, lado: Double)? = nil
        for lado in lados {
            guard let altura = rascunho.acomodar(tipo, altura: lugar.altura, lado: lado, tamanho: tamanho) else { continue }
            let distancia = abs(altura - lugar.altura)
            if let atual = escolhido, abs(atual.altura - lugar.altura) <= distancia + 0.0001 { continue }
            escolhido = (altura, lado)
        }

        guard let escolhido else {
            anunciar("Não cabe mais nenhum \(tipo.nome) na vela")
            return
        }
        // Alfinete: sai da primeira vaga livre do desenho pedido (ou de qualquer desenho)
        var estilo = rascunho.quantos(tipo) % Enfeite.quantosEstilos
        if tipo == .alfinete, let vaga = ArteAtelie.vagas.indices.first(where: {
            !vagasUsadas.contains($0) && (pedido == nil || ArteAtelie.vagas[$0].estilo == pedido)
        }) {
            vagasUsadas.insert(vaga)
            estilo = ArteAtelie.vagas[vaga].estilo
        }
        rascunho.enfeites.append(Enfeite(tipo: tipo, altura: escolhido.altura, lado: escolhido.lado, estilo: estilo))
        haptics.tique()
        let nome = DescricaoDoEnfeite.nome(tipo, estilo: estilo)
        let onde = "\(DescricaoDoEnfeite.altura(escolhido.altura)), \(DescricaoDoEnfeite.lado(escolhido.lado))"
        if abs(escolhido.altura - lugar.altura) > 0.03 {
            anunciar("Objeto reorganizado para evitar sobreposição. \(nome) \(onde)")
        } else {
            anunciar("\(nome) colocado \(onde)")
        }
    }

    // Tira o enfeite da vela (fica o furinho na cera) e ele volta para a caixinha
    private func remover(_ enfeite: Enfeite) {
        rascunho.enfeites.removeAll { $0.id == enfeite.id }
        if enfeite.tipo == .alfinete { devolverAlfinete(enfeite.desenho) }
        rascunho.marcas.append(Marca(altura: enfeite.altura, lado: enfeite.lado))
        haptics.tique()
        anunciar("Objeto retornado à caixinha")
    }

    // "Alfinete de estrela, lado esquerdo, perto do topo"
    private func rotulo(_ enfeite: Enfeite) -> String {
        "\(DescricaoDoEnfeite.nome(enfeite.tipo, estilo: enfeite.desenho)), \(DescricaoDoEnfeite.lado(enfeite.lado)), \(DescricaoDoEnfeite.altura(enfeite.altura))"
    }

    // Quantos alfinetes deste desenho ainda estão nas almofadas
    private func sobram(estilo: Int) -> Int {
        ArteAtelie.vagas.indices.filter { ArteAtelie.vagas[$0].estilo == estilo && !vagasUsadas.contains($0) }.count
    }

    // "Almofada com 2 alfinetes de estrela", "Almofada com 1 alfinete de coração e 2 de bolinha"
    private func rotuloDaAlmofada(_ almofada: Int) -> String {
        let partes = ArteAtelie.estilos(daAlmofada: almofada)
            .map { (quantos: sobram(estilo: $0), desenho: DescricaoDoEnfeite.desenho($0)) }
            .filter { $0.quantos > 0 }
        guard let primeira = partes.first else { return "Almofada sem alfinetes" }
        var texto = "Almofada com \(primeira.quantos) \(primeira.quantos == 1 ? "alfinete" : "alfinetes") de \(primeira.desenho)"
        for parte in partes.dropFirst() {
            texto += " e \(parte.quantos) de \(parte.desenho)"
        }
        return texto
    }

    private func textoDaCaixinha(_ sobram: Int) -> String {
        switch sobram {
        case 0: return "Vazia"
        case 1: return "Sobra um"
        default: return "Sobram \(sobram)"
        }
    }

    private func anunciar(_ texto: String) {
        AccessibilityNotification.Announcement(texto).post()
    }

    // Qual desenho tem a peça pega da almofada (alfinete) ou da caixinha
    private static func estiloDaPeca(_ tipo: TipoEnfeite, _ peca: Int?) -> Int {
        guard let peca else { return 0 }
        if tipo == .alfinete && arteExiste("almofada1") && ArteAtelie.vagas.indices.contains(peca) {
            return ArteAtelie.vagas[peca].estilo
        }
        return peca % Enfeite.quantosEstilos
    }

    // Um alfinete voltou para as almofadas: volta para uma vaga do desenho dele
    private func devolverAlfinete(_ estilo: Int) {
        if let vaga = vagaQueVaiVoltar(estilo) {
            vagasUsadas.remove(vaga)
        }
    }

    // A vaga para onde volta um alfinete deste desenho (uma vazia do mesmo desenho, ou qualquer vazia)
    private func vagaQueVaiVoltar(_ estilo: Int) -> Int? {
        let usadas = vagasUsadas.sorted()
        return usadas.last(where: { ArteAtelie.vagas[$0].estilo == estilo }) ?? usadas.last
    }

    // Ao abrir o ateliê: as vagas dos alfinetes que já estão na vela começam vazias
    private static func vagasOcupadas(por config: VelaConfig) -> Set<Int> {
        var usadas = Set<Int>()
        for enfeite in config.enfeites where enfeite.tipo == .alfinete {
            let livres = ArteAtelie.vagas.indices.filter { !usadas.contains($0) }
            if let vaga = livres.first(where: { ArteAtelie.vagas[$0].estilo == enfeite.desenho }) ?? livres.first {
                usadas.insert(vaga)
            }
        }
        return usadas
    }
}

// Medidas das almofadas e da bandeja (em pixels dos recortes)
private enum ArteAtelie {
    static let almofada1 = CGSize(width: 267, height: 231)
    static let almofada2 = CGSize(width: 408, height: 301)
    static let vaoEntreAlmofadas: CGFloat = 40
    static let alturaDosAlfinetes: CGFloat = 125     // quanto os alfinetes sobem acima das almofadas
    static let meioDaCabeca: CGFloat = 22            // x do meio da cabeça nos desenhos dos alfinetes

    // As 6 vagas (2 de cada desenho): estilo, almofada (0 ou 1), onde a ponta entra e o giro
    static let vagas: [(estilo: Int, almofada: Int, ponto: CGPoint, giro: Double)] = [
        (0, 0, CGPoint(x: 93, y: 40), -20),    // estrela
        (0, 0, CGPoint(x: 174, y: 44), 22),    // estrela
        (1, 1, CGPoint(x: 118, y: 92), -22),   // coração
        (2, 1, CGPoint(x: 184, y: 86), -6),    // bolinha
        (1, 1, CGPoint(x: 250, y: 86), 10),    // coração
        (2, 1, CGPoint(x: 314, y: 92), 26),    // bolinha
    ]

    // O retângulo que envolve a almofada e as cabeças dos alfinetes espetados nela, em pixels
    // da arte, contado a partir do canto de cima à esquerda da almofada.
    // Usa todas as vagas da almofada, para o quadrado do VoiceOver não mudar quando um alfinete sai.
    static func contornoDaAlmofada(_ almofada: Int) -> CGRect {
        let tamanho = almofada == 0 ? almofada1 : almofada2
        var contorno = CGRect(origin: .zero, size: tamanho)
        for vaga in vagas where vaga.almofada == almofada {
            let desenho = EnfeiteView.desenhoDoAlfinete(vaga.estilo)
            let comprimento = desenho.ponta.x - meioDaCabeca
            let angulo = (90 + vaga.giro) * .pi / 180
            let cabeca = CGPoint(x: vaga.ponto.x - comprimento * cos(angulo),
                                 y: vaga.ponto.y - comprimento * sin(angulo))
            let raio = desenho.tamanho.height / 2
            contorno = contorno.union(CGRect(x: cabeca.x - raio, y: cabeca.y - raio,
                                             width: raio * 2, height: raio * 2))
        }
        return contorno
    }

    // Os desenhos de cada almofada, na ordem em que aparecem (0: estrela; 1: coração e bolinha)
    static func estilos(daAlmofada almofada: Int) -> [Int] {
        var estilos: [Int] = []
        for vaga in vagas where vaga.almofada == almofada && !estilos.contains(vaga.estilo) {
            estilos.append(vaga.estilo)
        }
        return estilos
    }

    static let bandeja = CGSize(width: 925, height: 210)
    static let bandejaFrente = CGSize(width: 920, height: 78)
    static let frenteX: CGFloat = 3                  // onde a parte da frente fica, dentro da bandeja
    static let frenteY: CGFloat = 132
    // Onde o pé das almofadas fica dentro da bandeja (um pouco atrás da borda da frente)
    static let fundoDasAlmofadasNaBandeja: CGFloat = 165
}

private struct LayoutAtelie {
    let tamanho: CGSize
    var margemDeBaixo: CGFloat = 0   // a área segura de baixo (a barrinha do iPhone)
    var centroX: CGFloat { tamanho.width / 2 }
    // A borda de baixo do aparelho (passa da área segura)
    var fundoDaTela: CGFloat { tamanho.height + margemDeBaixo }
    var baseY: CGFloat { tamanho.height * 0.68 }   // (era 0,64: a vela e o prato desceram um pouco)
    var alturaMaxima: CGFloat { larguraVela * ArteVela.alturaMaxima / ArteVela.largura }   // mesma proporção da arte
    var larguraVela: CGFloat { min(tamanho.width * 0.17, tamanho.height * 0.48 * ArteVela.largura / ArteVela.alturaMaxima) }
    var caixinha: CGSize { CGSize(width: min(tamanho.width * 0.9, 420), height: tamanho.height * 0.11) }
    var caixinhaY: CGFloat { tamanho.height * 0.78 }
    var apoioDasAlmofadas: CGFloat { tamanho.height - 24 }   // onde as almofadas apoiam (embaixo)

    func alturaCheia(_ posicao: Double) -> CGFloat {
        GeometriaVela.alturaCheia(posicao: posicao, alturaMaxima: alturaMaxima)
    }

    // O pavio (da ponta até onde a cera começa), na mesma escala da vela
    var pavio: CGFloat { larguraVela * ArteVela.pavio / ArteVela.largura }

    // Onde fica o topo da CERA na tela para cada posição do slider
    func topoDaCera(_ posicao: Double) -> CGFloat {
        baseY - alturaCheia(posicao) + pavio
    }
}
