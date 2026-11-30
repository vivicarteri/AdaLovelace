import SwiftUI

struct CenaDoPalcoView: View {
    let modelo: PalcoViewModel
    @EnvironmentObject private var sessao: SessaoVela
    let g: LayoutPalco
    let caixa: MedidasCaixa
    let geo: GeometryProxy
    let rotorDaCena: Namespace.ID

    var body: some View {
        if sessao.foraDaCaixa || modelo.cameraAtiva {
            TeatroSombrasView(entrar: modelo.entrarNaCaixa,
                              aberturaCaixa: modelo.aberturaCaixa,
                              conteudoDaCaixa: modelo.mostrarMiniatura ? miniaturaDoPalco(g, geo) : nil,

                              congelado: false,
                              mostrarCamadas: !modelo.trocandoCena,
                              margens: geo.safeAreaInsets)
                .modifier(EfeitoCamera(z: modelo.camera, zoomFinal: caixa.zoomFinal,
                                       alvo: caixa.alvoDaCamera, tela: geo.size))
                .transition(.opacity)
        } else if modelo.personalizando {
            AtelieView(config: sessao.config, haptics: sessao.haptics) {
                modelo.fecharAtelie()
            } confirmar: { nova in
                modelo.confirmarAtelie(nova)
            }
            .transition(.opacity)
        } else {
            InteriorDaCaixaView(modelo: modelo, g: g, rotorDaCena: rotorDaCena)
                .transition(.opacity)
        }
    }

    private func miniaturaDoPalco(_ g: LayoutPalco, _ geo: GeometryProxy) -> AnyView {
        AnyView(
            InteriorDaCaixaView(modelo: modelo, g: g, rotorDaCena: rotorDaCena, miniatura: true)
                .frame(width: geo.size.width, height: geo.size.height)
                .safeAreaPadding(geo.safeAreaInsets)
        )
    }
}
