//  TelaDaTV.swift
//  AirPlay (ou cabo HDMI): quando o iPhone ou o iPad manda a tela para uma TV, a TV deixa de
//  só espelhar o celular (em pé, com faixas pretas) e mostra a cena LARGA, do tamanho da TV:
//  a floresta, a vela e o prato, ou o teatro de sombras. Sem botões, sem caixa de fósforos e
//  sem dicas: ninguém toca na TV. O iPhone continua igual e vira o "controle" (acender,
//  soprar, personalizar). A vela é a mesma nos dois (a mesma Sessao).
//
//  Como funciona: o iOS oferece uma "segunda janela" para telas externas
//  (UISceneSession.Role.windowExternalDisplayNonInteractive). O DelegadoDoApp diz ao iOS que
//  essa janela é a TelaDaTV.

import SwiftUI
#if os(iOS)
import UIKit
#endif

struct TelaDaTV: View {
    @EnvironmentObject private var sessao: Sessao
    @AppStorage(Chaves.iluminacaoDramatica) private var iluminacaoDramatica = true

    var body: some View {
        ZStack {
            Color.black
            if sessao.foraDaCaixa {
                // O iPhone está no teatro de sombras: a TV mostra a parede com as sombras
                TeatroSombrasView(entrar: {}, mostrarCamadas: false)
                    .allowsHitTesting(false)
                    .transition(.opacity)
            } else {
                GeometryReader { geo in
                    palco(LayoutPalco(geo: geo))
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.8), value: sessao.foraDaCaixa)
        .ignoresSafeArea()
        .accessibilityHidden(true)   // a TV não recebe toques; o VoiceOver fica no iPhone
    }

    // O mesmo palco da PalcoView (dentroDaCaixa), só com o que se vê
    private func palco(_ g: LayoutPalco) -> some View {
        let estado = sessao.estado
        let acesa = estado == .acesa
        let alturaCheia = g.alturaCheia(sessao.config.posicaoSlider)
        let espacoChama = VelaView.espacoChama(largura: g.larguraVela)
        let topoCera = g.baseY - alturaCheia * CGFloat(1 - sessao.progresso)
        // A cortina dos lados fecha com a vela nova ou que acabou, e abre quando a vela é acesa
        let cortinaFechada = estado == .nova || estado == .acabou

        return ZStack {
            CenarioView(acesa: acesa, progresso: sessao.progresso,
                        mostrarPersonagens: estado == .acesa || estado == .apagada, quadro: g.quadro,
                        linhaDeCima: MedidasBarraDoPalco.linhaDasEstrelas)

            CortinaLateralView(fechada: cortinaFechada)

            Color.black.opacity(acesa ? MedidasDoPalco.escuroComVelaAcesa : MedidasDoPalco.escuroComVelaApagada)
                .animation(.easeInOut(duration: acesa ? 0.1 : 1.2), value: acesa)

            if acesa && iluminacaoDramatica {
                LuzDaVela(chama: CGPoint(x: g.centroX, y: topoCera - g.larguraVela * 0.7),
                          tela: g.tamanho, progresso: sessao.progresso)
                    .transition(.opacity.animation(.easeOut(duration: 0.1)))
            }

            if acesa {
                RadialGradient(colors: [Cores.dourado.opacity(0.55), .clear],
                               center: .center, startRadius: 4, endRadius: g.larguraVela * 4)
                    .frame(width: g.larguraVela * 8, height: g.larguraVela * 8)
                    .position(x: g.centroX, y: topoCera - g.larguraVela * 0.7)
                    .transition(.opacity.animation(.easeOut(duration: 0.1)))
            }

            VelaView(alturaCheia: alturaCheia,
                     largura: g.larguraVela,
                     progresso: sessao.progresso,
                     acesa: acesa,
                     destaque: acesa,
                     apagouEm: sessao.apagouEm,
                     enfeites: sessao.config.enfeites,
                     caidos: sessao.caidos)
                .position(x: g.centroX, y: g.baseY - (alturaCheia + espacoChama) / 2)
                .mask(alignment: .top) { Rectangle().frame(height: g.baseY + 2) }

            SuporteView(largura: g.larguraVela)
                .position(x: g.centroX + SuporteView.desvioX(largura: g.larguraVela),
                          y: g.baseY + SuporteView.desvioY(largura: g.larguraVela))
        }
        .frame(width: g.tamanho.width, height: g.tamanho.height)
        .allowsHitTesting(false)
    }
}

#if os(iOS)
// Diz ao iOS qual tela usar em cada janela: a de sempre no aparelho e a TelaDaTV na TV.
final class DelegadoDoApp: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     configurationForConnecting sessao: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        if sessao.role == .windowExternalDisplayNonInteractive {
            let configuracao = UISceneConfiguration(name: "TV", sessionRole: sessao.role)
            configuracao.delegateClass = DelegadoDaTV.self
            return configuracao
        }
        // Janela do aparelho: sem dizer quem cuida dela, o SwiftUI cuida, como sempre
        return UISceneConfiguration(name: nil, sessionRole: sessao.role)
    }
}

// A janela da TV: mostra a TelaDaTV com a mesma vela do aparelho
final class DelegadoDaTV: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let cena = scene as? UIWindowScene else { return }
        let janela = UIWindow(windowScene: cena)
        let tela = TelaDaTV()
            .environmentObject(Sessao.doApp)
            .preferredColorScheme(.dark)
            .environment(\.font, ADAFont.font(for: .body))
        janela.rootViewController = UIHostingController(rootView: tela)
        janela.isHidden = false
        window = janela
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        window = nil   // tirou o AirPlay: a TV volta a ser só da TV
    }
}
#endif
