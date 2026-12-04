import SwiftUI

struct PavioDaVela: View {
    let largura: CGFloat
    let acesa: Bool
    let apagouEm: Date?
    let fumacaCurta: Bool
    let movimento: Movimento?

    private var usaArte: Bool { arteExiste("velaCorpo") }
    private var escalaArte: CGFloat { largura / ArteVela.largura }

    var body: some View {
        ZStack(alignment: .bottom) {
            if !usaArte {
                Capsule()
                    .fill(Color("tinta"))
                    .frame(width: 3, height: largura * 0.22)
            }
            if acesa {
                Group {
                    if usaArte {
                        ChamaView(tamanho: ArteVela.chamaAltura * escalaArte,
                                  movimento: movimento, ancora: ArteVela.ancoraDaChama)
                            .offset(x: ArteVela.chamaDesvioX * escalaArte, y: ArteVela.chamaDentro * escalaArte)
                    } else {
                        ChamaView(tamanho: largura * 1.2, movimento: movimento)
                            .offset(y: -largura * 0.12)
                    }
                }
                .transition(.scale(scale: 0.2, anchor: .bottom).combined(with: .opacity))
            }
            if !acesa, let apagouEm {
                FumacaDaVela(desde: apagouEm, largura: largura,
                             fonte: usaArte ? CGPoint(x: ArteVela.chamaDesvioX * escalaArte,
                                                      y: -ArteVela.pavio * escalaArte)
                                            : CGPoint(x: 0, y: -largura * 0.22),
                             curta: fumacaCurta)
            }
        }
    }
}
