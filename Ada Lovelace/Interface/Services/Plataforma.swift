//  Plataforma.swift
//  O que muda entre iPhone/iPad e Mac.

import SwiftUI

// No Mac não existe UIImage; a imagem do Assets é NSImage. Este apelido deixa o resto do
// código usar UIImage(named:) igual nos dois.
#if os(macOS)
import AppKit

typealias UIImage = NSImage

extension NSImage {
    var cgImage: CGImage? { cgImage(forProposedRect: nil, context: nil, hints: nil) }
}
#endif

// MARK: - Mouse no Mac
//
// No Mac o cursor vira mãozinha em cima do que dá para clicar, e os botões crescem um pouquinho
// quando o mouse passa por cima (como no iPad com trackpad). No iPhone e no iPad nada muda.

// ⚙️ Quanto o botão cresce com o mouse em cima
private let crescimentoNoMouse: CGFloat = 1.06

private struct CursorDeClique: ViewModifier {
    var destaque: Bool
    @State private var mouseEmCima = false

    func body(content: Content) -> some View {
        #if os(macOS)
        content
            .scaleEffect(destaque && mouseEmCima ? crescimentoNoMouse : 1)
            .animation(.easeOut(duration: 0.15), value: mouseEmCima)
            .onHover { mouseEmCima = $0 }
            .pointerStyle(.link)
        #else
        content
        #endif
    }
}

private struct CursorDeArraste: ViewModifier {
    func body(content: Content) -> some View {
        #if os(macOS)
        content.pointerStyle(.grabIdle)
        #else
        content
        #endif
    }
}

extension View {
    /// Mac: mãozinha em cima e (com destaque) o botão cresce um pouco quando o mouse passa.
    func cursorDeClique(destaque: Bool = true) -> some View { modifier(CursorDeClique(destaque: destaque)) }
    /// Mac: mãozinha aberta, de "pegar", em cima do que se arrasta.
    func cursorDeArraste() -> some View { modifier(CursorDeArraste()) }
}
