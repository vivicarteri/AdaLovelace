import SwiftUI

struct TomDaSombraDoCeu: ViewModifier {
    var ativo: Bool
    static let tom = Color.black

    func body(content: Content) -> some View {
        if ativo {
            content
                .grayscale(1)
                .colorMultiply(TomDaSombraDoCeu.tom)
        } else {
            content
        }
    }
}
