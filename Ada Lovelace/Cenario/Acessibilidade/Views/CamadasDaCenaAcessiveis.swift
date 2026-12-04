import SwiftUI

struct CamadasDaCenaAcessiveis: View {
    static let idDaVela = "estadoDaVela"

    var camadas: [CamadaDescrita]
    var estadoDaVela: String? = nil
    var rotor: Namespace.ID

    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(camadas) { camada in
                    let alto = geo.size.height * camada.faixa.lowerBound
                    let baixo = geo.size.height * camada.faixa.upperBound
                    if let parte = camada.aoVivo {
                        TimelineView(.periodic(from: .now, by: 1)) { contexto in
                            let agora = CenaAoVivo.agora(parte, contexto.date, tela: geo.size,
                                                         reduzirMovimento: reduzirMovimento)
                            AlvoAcessivel()
                                .frame(width: geo.size.width * agora.largura, height: max(1, baixo - alto))
                                .position(x: geo.size.width * agora.x, y: (alto + baixo) / 2)
                                .accessibilityElement()
                                .accessibilityLabel("\(camada.descricao) \(agora.frase)")
                                .accessibilityRotorEntry(id: camada.id, in: rotor)
                        }
                    } else {
                        AlvoAcessivel()
                            .frame(width: geo.size.width * 0.7, height: max(1, baixo - alto))
                            .position(x: geo.size.width / 2, y: (alto + baixo) / 2)
                            .accessibilityElement()
                            .accessibilityLabel(camada.descricao)
                            .accessibilityRotorEntry(id: camada.id, in: rotor)
                    }
                }
                if let estadoDaVela {
                    AlvoAcessivel()
                        .frame(width: 44, height: 44)
                        .position(x: geo.size.width * 0.82, y: geo.size.height * 0.74)
                        .accessibilityElement()
                        .accessibilityLabel("Estado da vela")
                        .accessibilityValue(estadoDaVela)
                        .accessibilityRotorEntry(id: Self.idDaVela, in: rotor)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityElement(children: .contain)
        .accessibilitySortPriority(-1)
    }
}
