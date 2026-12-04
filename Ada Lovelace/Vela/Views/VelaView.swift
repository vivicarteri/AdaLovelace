import SwiftUI

struct VelaView: View {
    var alturaCheia: CGFloat
    var largura: CGFloat
    var progresso: Double = 0
    var acesa = false
    var destaque = false
    var apagouEm: Date? = nil
    var fumacaCurta = false
    var movimento: Movimento? = nil
    var enfeites: [Enfeite] = []
    var caidos: Set<UUID> = []
    var marcas: [Marca] = []
    var quedaComFisica = false
    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento

    private var alturaCera: CGFloat { max(3, alturaCheia * CGFloat(1 - progresso)) }
    private var espacoChama: CGFloat { GeometriaVela.espacoChama(largura: largura) }

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.clear

            enfeitesDaVela.alfinetesAtras
            CorpoDaVela(largura: largura, altura: alturaCera, progresso: progresso,
                        acesa: acesa, destaque: destaque)
            enfeitesDaVela.furinhosEPenduricalhos
            PavioDaVela(largura: largura, acesa: acesa, apagouEm: apagouEm,
                        fumacaCurta: fumacaCurta, movimento: movimento)
                .offset(y: -alturaCera)
        }
        .frame(width: largura * 3, height: alturaCheia + espacoChama, alignment: .bottom)
        .animation(.easeOut(duration: acesa ? 0.1 : 0.4), value: acesa)
    }

    private var enfeitesDaVela: CamadasDeEnfeites {
        CamadasDeEnfeites(largura: largura, alturaCheia: alturaCheia, espacoChama: espacoChama,
                          enfeites: enfeites, caidos: caidos, marcas: marcas,
                          quedaComFisica: quedaComFisica, reduzirMovimento: reduzirMovimento)
    }
}

#Preview("VelaView: tamanhos") {
    let largura: CGFloat = 40
    HStack(alignment: .bottom, spacing: 100) {
        ForEach([0.0, 0.4, 1.0], id: \.self) { posicao in
            VStack(spacing: 0) {
                VelaView(alturaCheia: GeometriaVela.alturaCheia(posicao: posicao, alturaMaxima: 420),
                         largura: largura, acesa: true)
                    .overlay(alignment: .bottom) {
                        SuporteView(largura: largura)
                            .offset(x: MedidasDoSuporte.desvioX(largura: largura),
                                    y: MedidasDoSuporte.desvioY(largura: largura))
                    }
                    .padding(.bottom, MedidasDoSuporte.altura(largura: largura) / 2 + MedidasDoSuporte.desvioY(largura: largura))
                Text("\(VelaConfig.minutos(para: posicao)) min")
                    .adaFont(.caption)
                    .foregroundStyle(Color("papel"))
                    .padding(.top, 8)
            }
        }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color("fundoEscuro"))
}

#Preview("VelaView: queimando") {
    @Previewable @State var progresso = 0.0
    @Previewable @State var acesa = true
    @Previewable @State var apagouEm: Date? = nil
    @Previewable @State var enfeites = [
        Enfeite(tipo: .alfinete, altura: 0.8, lado: -1),
        Enfeite(tipo: .penduricalho, altura: 0.6, lado: 1),
        Enfeite(tipo: .alfinete, altura: 0.35, lado: 1),
        Enfeite(tipo: .penduricalho, altura: 0.25, lado: -1),
    ]
    @Previewable @State var marcas = [Marca(altura: 0.5, lado: -1)]
    let largura: CGFloat = 60
    let caidos = Set(enfeites.filter { $0.altura >= 1 - progresso }.map(\.id))

    VStack {
        Spacer()
        VStack(spacing: 0) {
            VelaView(alturaCheia: 320, largura: largura, progresso: progresso, acesa: acesa,
                     apagouEm: apagouEm, enfeites: enfeites, caidos: caidos, marcas: marcas)
                .overlay(alignment: .bottom) {
                    SuporteView(largura: largura)
                        .offset(x: MedidasDoSuporte.desvioX(largura: largura),
                                y: MedidasDoSuporte.desvioY(largura: largura))
                }
                .padding(.bottom, MedidasDoSuporte.altura(largura: largura) / 2 + MedidasDoSuporte.desvioY(largura: largura))
        }
        Spacer()
        VStack {
            Slider(value: $progresso, in: 0...1) { Text("Progresso da vela") }
            Button(acesa ? "Apagar" : "Acender") {
                if acesa { apagouEm = .now }
                acesa.toggle()
            }
            .buttonStyle(.borderedProminent)
            .tint(Color("tinta"))
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
        .padding()
    }
    .frame(maxWidth: .infinity)
    .background(Color("fundoEscuro"))
}
