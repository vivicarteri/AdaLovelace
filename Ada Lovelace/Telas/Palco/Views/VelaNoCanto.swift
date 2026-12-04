//  VelaNoCanto.swift  (Mac)
//  O "bichinho": quando a pessoa sai do app no Mac, a vela fica no canto da tela,
//  por cima das outras janelas (também de apps em tela cheia), queimando junto com a do app.
//
//  Como funciona:
//  - Sair do app (clicar em outro app) ou minimizar a janela → a vela aparece no canto.
//  - A janela do app voltar a ficar na frente → a vela do canto some.
//  - Clicar na vela do canto → volta para o app.
//  - Arrastar a vela do canto → muda ela de lugar (e ela lembra o lugar).
//
//  Por que um NSPanel (AppKit) e não uma janela do SwiftUI: só um painel que NÃO ativa o app
//  ao ser clicado ("nonactivating") consegue ficar por cima de outro app em tela cheia.

#if os(macOS)
import AppKit
import SwiftUI

enum VelaNoCanto {
    static let idDoApp = "principal"

    // ⚙️ Tamanho da vela no canto (largura da vela, em pontos) e altura da vela mais alta
    static let largura: CGFloat = 26
    static let alturaMaxima: CGFloat = 150

    // ⚙️ Distância da vela até a borda da tela
    static let margem: CGFloat = 24

    // ⚙️ Quanto o mouse precisa andar para virar "arrastar" (menos que isso é um clique)
    static let distanciaDoArraste: CGFloat = 3
}

// MARK: - O painel

@MainActor
final class PainelDaVela {
    static let shared = PainelDaVela()

    private var painel: NSPanel?
    // Quem sabe trazer a janela do app de volta (vem da própria janela do app)
    var voltarParaOApp: () -> Void = {}

    func mostrar(sessao: SessaoVela) {
        let painel = self.painel ?? criar(sessao: sessao)
        self.painel = painel
        painel.orderFrontRegardless()   // aparece sem tirar o foco do app em que a pessoa está
    }

    func esconder() {
        painel?.orderOut(nil)
    }

    private func criar(sessao: SessaoVela) -> NSPanel {
        let vista = HospedeDaVela(rootView: AnyView(
            VelaNoCantoView(painel: self).environmentObject(sessao).preferredColorScheme(.dark)
        ))
        let tamanho = vista.fittingSize

        let painel = NSPanel(contentRect: NSRect(origin: .zero, size: tamanho),
                             styleMask: [.borderless, .nonactivatingPanel],
                             backing: .buffered, defer: false)
        painel.contentView = vista
        painel.isFloatingPanel = true
        painel.level = .floating                 // por cima das janelas normais
        painel.collectionBehavior = [
            .canJoinAllSpaces,                   // em todas as mesas (Spaces)
            .fullScreenAuxiliary,                // e por cima de apps em tela cheia
            .ignoresCycle                        // fora do ⌘` (trocar de janela)
        ]
        painel.hidesOnDeactivate = false         // painel some quando o app sai da frente; a vela não pode
        painel.becomesKeyOnlyIfNeeded = true
        painel.isOpaque = false
        painel.backgroundColor = .clear
        painel.hasShadow = false
        painel.isReleasedWhenClosed = false

        // Canto de baixo, à direita (no AppKit o y cresce para cima)
        if let tela = NSScreen.main?.visibleFrame {
            painel.setFrameOrigin(NSPoint(x: tela.maxX - tamanho.width - VelaNoCanto.margem,
                                          y: tela.minY + VelaNoCanto.margem))
        }
        return painel
    }

    // Arrastar: o painel acompanha o mouse (na tela inteira, não dentro da vela)
    private var inicioDoArraste: (mouse: NSPoint, janela: NSPoint)?

    func arrastando() {
        guard let painel else { return }
        let mouse = NSEvent.mouseLocation
        if inicioDoArraste == nil { inicioDoArraste = (mouse, painel.frame.origin) }
        guard let inicio = inicioDoArraste else { return }
        painel.setFrameOrigin(NSPoint(x: inicio.janela.x + mouse.x - inicio.mouse.x,
                                      y: inicio.janela.y + mouse.y - inicio.mouse.y))
    }

    func soltou() { inicioDoArraste = nil }
}

// O primeiro clique já vale, mesmo com outro app na frente (sem precisar "acordar" a vela antes)
private final class HospedeDaVela: NSHostingView<AnyView> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

// MARK: - A vela pequena

// No mesmo estado da vela do app (acesa, derretendo, alfinetes…).
struct VelaNoCantoView: View {
    @EnvironmentObject private var sessao: SessaoVela
    let painel: PainelDaVela

    var body: some View {
        let largura = VelaNoCanto.largura
        let alturaCheia = GeometriaVela.alturaCheia(posicao: sessao.config.posicaoSlider,
                                                    alturaMaxima: VelaNoCanto.alturaMaxima)
        let espacoChama = GeometriaVela.espacoChama(largura: largura)
        let suporte = MedidasDoSuporte.altura(largura: largura)
        let desvioY = MedidasDoSuporte.desvioY(largura: largura)
        // O painel tem sempre o tamanho da vela mais alta: não pula quando a vela muda
        let alturaDaVelaMaisAlta = VelaNoCanto.alturaMaxima + espacoChama
        let larguraTela = max(largura * 5, PainelLargura.suporte(largura) + 16)
        let baseY = alturaDaVelaMaisAlta + 8
        let alturaTela = baseY + max(0, desvioY + suporte / 2) + 8
        let acesa = sessao.estado == .acesa
        let chama = CGPoint(x: larguraTela / 2,
                            y: baseY - alturaCheia * CGFloat(1 - sessao.progresso) - largura * 0.7)

        ZStack {
            // Brilho em volta da chama
            if acesa {
                RadialGradient(colors: [Color("dourado").opacity(0.45), .clear],
                               center: .center, startRadius: 2, endRadius: largura * 2.5)
                    .frame(width: largura * 5, height: largura * 5)
                    .position(chama)
                    .allowsHitTesting(false)
            }

            VelaView(alturaCheia: alturaCheia,
                     largura: largura,
                     progresso: sessao.progresso,
                     acesa: acesa,
                     apagouEm: sessao.apagouEm,
                     enfeites: sessao.config.enfeites,
                     caidos: sessao.caidos)
                .position(x: larguraTela / 2, y: baseY - (alturaCheia + espacoChama) / 2)

            SuporteView(largura: largura)
                .position(x: larguraTela / 2 + MedidasDoSuporte.desvioX(largura: largura),
                          y: baseY + desvioY)
        }
        .frame(width: larguraTela, height: alturaTela)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: VelaNoCanto.distanciaDoArraste)
                .onChanged { _ in painel.arrastando() }
                .onEnded { _ in painel.arrastando(); painel.soltou() }   // acerta o último pedacinho
        )
        // Clicar na vela volta para o app
        .onTapGesture { painel.voltarParaOApp() }
        .help("Voltar para o Candle Tales")
        .accessibilityElement()
        .accessibilityLabel("Vela do Candle Tales")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { painel.voltarParaOApp() }
    }
}

// A largura do suporte na escala da vela pequena (o suporte é mais largo que a vela)
private enum PainelLargura {
    static func suporte(_ largura: CGFloat) -> CGFloat {
        PosicaoArte.suporte.width * largura / ArteVela.largura
    }
}

// MARK: - Quando mostrar

// Fica na janela do APP: mostra ou esconde a vela do canto conforme a pessoa sai ou volta.
//
// Regra: a vela do canto aparece quando o app NÃO está na frente, ou quando a janela dele está
// minimizada ou fechada. Com o app na frente e a janela na tela (também em tela cheia), ela some.
// Em vez de confiar num aviso só (antes era só "a janela virou a principal", que nem sempre chega,
// por exemplo ao voltar para um app em tela cheia), a cada aviso do Mac a regra é conferida de novo.
struct MostrarVelaNoCanto: ViewModifier {
    // Vem direto do MyApp (o .environmentObject fica DENTRO deste modificador, não chega aqui)
    let sessao: SessaoVela
    @Environment(\.openWindow) private var openWindow
    @State private var janelaDoApp: NSWindow?

    private static let avisos: [Notification.Name] = [
        NSApplication.didBecomeActiveNotification,   // voltou para o app
        NSApplication.didResignActiveNotification,   // saiu do app
        NSApplication.didHideNotification,           // ⌘H
        NSApplication.didUnhideNotification,
        NSWindow.didBecomeKeyNotification,
        NSWindow.didMiniaturizeNotification,          // minimizou a janela
        NSWindow.didDeminiaturizeNotification,
        NSWindow.willCloseNotification,               // fechou a janela (o app continua aberto)
        NSWindow.didEnterFullScreenNotification,
        NSWindow.didExitFullScreenNotification
    ]

    func body(content: Content) -> some View {
        content
            .background(LeitorDeJanela { janelaDoApp = $0 })
            .onAppear {
                PainelDaVela.shared.voltarParaOApp = { [openWindow] in
                    NSApp.activate()
                    openWindow(id: VelaNoCanto.idDoApp)
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: Self.avisos[0])) { _ in conferir() }
            .onReceive(NotificationCenter.default.publisher(for: Self.avisos[1])) { _ in conferir() }
            .onReceive(NotificationCenter.default.publisher(for: Self.avisos[2])) { _ in conferir() }
            .onReceive(NotificationCenter.default.publisher(for: Self.avisos[3])) { _ in conferir() }
            .onReceive(NotificationCenter.default.publisher(for: Self.avisos[4])) { _ in conferir() }
            .onReceive(NotificationCenter.default.publisher(for: Self.avisos[5])) { _ in conferir() }
            .onReceive(NotificationCenter.default.publisher(for: Self.avisos[6])) { _ in conferir() }
            .onReceive(NotificationCenter.default.publisher(for: Self.avisos[7])) { _ in conferir() }
            .onReceive(NotificationCenter.default.publisher(for: Self.avisos[8])) { _ in conferir() }
            .onReceive(NotificationCenter.default.publisher(for: Self.avisos[9])) { _ in conferir() }
    }

    private func conferir() {
        // Espera o Mac terminar a troca (ativar, minimizar, fechar…) antes de olhar o estado
        DispatchQueue.main.async {
            // Ainda sem janela (o app está abrindo): nada de vela no canto
            guard let janela = janelaDoApp else { PainelDaVela.shared.esconder(); return }
            let janelaNaTela = janela.isVisible && !janela.isMiniaturized
            if NSApp.isActive && !NSApp.isHidden && janelaNaTela {
                PainelDaVela.shared.esconder()
            } else {
                PainelDaVela.shared.mostrar(sessao: sessao)
            }
        }
    }
}

// Entrega a NSWindow em que a view está.
private struct LeitorDeJanela: NSViewRepresentable {
    var entregar: (NSWindow) -> Void

    func makeNSView(context: Context) -> NSView { Leitor(entregar: entregar) }
    func updateNSView(_ nsView: NSView, context: Context) {}

    private final class Leitor: NSView {
        let entregar: (NSWindow) -> Void
        init(entregar: @escaping (NSWindow) -> Void) {
            self.entregar = entregar
            super.init(frame: .zero)
        }
        required init?(coder: NSCoder) { nil }
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            if let window { entregar(window) }
        }
    }
}
#endif
