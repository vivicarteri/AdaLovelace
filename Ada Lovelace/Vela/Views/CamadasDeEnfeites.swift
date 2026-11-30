import SwiftUI

struct CamadasDeEnfeites {
    let largura: CGFloat
    let alturaCheia: CGFloat
    let espacoChama: CGFloat
    let enfeites: [Enfeite]
    let caidos: Set<UUID>
    let marcas: [Marca]
    let quedaComFisica: Bool
    let reduzirMovimento: Bool

    private static let afastamentoNaQueda: CGFloat = 0.4
    private static let giroNaQueda: Double = 120

    private var alturaMaxima: CGFloat { largura * ArteVela.alturaMaxima / ArteVela.largura }

    var alfinetesAtras: some View {
        let larguraTotal = largura * 3
        let alturaTotal = alturaCheia + espacoChama
        let meioX = larguraTotal / 2
        let espessura = MedidasDoEnfeite.espessuraDaAgulha(largura: largura)
        return ZStack {
            ForEach(enfeites.filter { $0.tipo == .alfinete && !caidos.contains($0.id) }) { enfeite in
                let h = CGFloat(enfeite.altura) * alturaCheia
                let meio = GeometriaVela.meioDoEnfeite(.alfinete, estilo: enfeite.desenho, lado: enfeite.lado,
                                                  altura: h, largura: largura, alturaCera: alturaCheia)
                let tamanho = MedidasDoEnfeite.tamanho(.alfinete, estilo: enfeite.desenho, largura: largura)
                let ponta = MedidasDoEnfeite.ponta(.alfinete, estilo: enfeite.desenho, largura: largura)
                let pontaX = meio.x + (enfeite.lado < 0 ? ponta.x - tamanho.width / 2
                                                        : tamanho.width / 2 - ponta.x)
                let linha = alturaTotal - h
                let centro = CGPoint(x: meioX + meio.x, y: linha + meio.y)
                Group {
                    Capsule()
                        .fill(Color("agulhaDoAlfinete"))
                        .frame(width: abs(pontaX) + espessura * 2, height: espessura)
                        .position(x: meioX + pontaX / 2, y: linha)
                        .transition(.asymmetric(insertion: .opacity,
                                                removal: quedaComFisica ? .opacity.animation(.easeOut(duration: 0.1))
                                                                        : .identity))
                    EnfeiteView(tipo: .alfinete, lado: enfeite.lado, largura: largura, estilo: enfeite.desenho)
                        .position(centro)
                        .transition(.asymmetric(insertion: .opacity,
                                                removal: quedaComFisica
                                                    ? quedaDoAlfinete(lado: enfeite.lado, altura: h, centro: centro,
                                                                      tamanho: tamanho,
                                                                      vista: CGSize(width: larguraTotal, height: alturaTotal))
                                                    : .identity))
                }
            }
        }
        .frame(width: larguraTotal, height: alturaTotal)
        .animation(.easeIn(duration: Haptics.tempoQueda), value: caidos)
        .accessibilityHidden(true)
    }

    private func quedaDoAlfinete(lado: Double, altura: CGFloat, centro: CGPoint,
                                 tamanho: CGSize, vista: CGSize) -> AnyTransition {
        let ateOPrato = QuedaDoEnfeite.tempo(distancia: altura, alturaMaxima: alturaMaxima)
        guard !reduzirMovimento else { return .opacity.animation(.easeIn(duration: ateOPrato)) }
        let sinal: CGFloat = lado < 0 ? -1 : 1
        let distancia = altura + max(tamanho.width, tamanho.height)
        let caindo = QuedaDoAlfinete(deslocamento: CGSize(width: sinal * largura * Self.afastamentoNaQueda,
                                                          height: distancia),
                                     giro: Double(sinal) * Self.giroNaQueda,
                                     ancora: UnitPoint(x: centro.x / max(1, vista.width),
                                                       y: centro.y / max(1, vista.height)))
        let duracao = QuedaDoEnfeite.tempo(distancia: distancia, alturaMaxima: alturaMaxima)
        return .modifier(active: caindo, identity: caindo.parado)
            .animation(.timingCurve(1.0 / 3, 0, 2.0 / 3, 1.0 / 3, duration: duracao))
    }

    var furinhosEPenduricalhos: some View {
        let larguraTotal = largura * 3
        let alturaTotal = alturaCheia + espacoChama
        let meioX = larguraTotal / 2
        return ZStack {
            ForEach(marcas) { marca in
                let h = CGFloat(marca.altura) * alturaCheia
                let borda = bordaDaCera(lado: marca.lado, altura: h)
                Circle()
                    .fill(Color("tinta").opacity(0.45))
                    .frame(width: 5, height: 5)
                    .position(x: meioX + borda + (marca.lado < 0 ? 4 : -4), y: alturaTotal - h)
            }

            ForEach(enfeites.filter { $0.tipo != .alfinete && !caidos.contains($0.id) }) { enfeite in
                let h = CGFloat(enfeite.altura) * alturaCheia
                let borda = meioX + bordaDaCera(lado: enfeite.lado, altura: h)
                let meio = GeometriaVela.meioDoEnfeite(enfeite.tipo, estilo: enfeite.desenho, lado: enfeite.lado,
                                                  altura: h, largura: largura, alturaCera: alturaCheia)
                EnfeiteView(tipo: enfeite.tipo, lado: enfeite.lado, largura: largura, estilo: enfeite.desenho)
                    .position(x: meioX + meio.x, y: alturaTotal - h + meio.y)
                    .mask(alignment: enfeite.lado < 0 ? .leading : .trailing) {
                        Rectangle().frame(width: max(0, enfeite.lado < 0 ? borda : larguraTotal - borda))
                    }
                    .transition(.asymmetric(insertion: .opacity,
                                            removal: .offset(y: alturaCheia).combined(with: .opacity)))
            }
        }
        .frame(width: larguraTotal, height: alturaTotal)
        .animation(.easeIn(duration: Haptics.tempoQueda), value: caidos)
    }

    private func bordaDaCera(lado: Double, altura h: CGFloat) -> CGFloat {
        GeometriaVela.bordaDaCera(lado: lado, altura: h, largura: largura, alturaCera: alturaCheia)
    }

}

private struct QuedaDoAlfinete: ViewModifier {
    var deslocamento: CGSize
    var giro: Double
    var ancora: UnitPoint

    var parado: QuedaDoAlfinete {
        QuedaDoAlfinete(deslocamento: .zero, giro: 0, ancora: ancora)
    }

    func body(content: Content) -> some View {
        content
            .rotationEffect(.degrees(giro), anchor: ancora)
            .offset(deslocamento)
    }
}

