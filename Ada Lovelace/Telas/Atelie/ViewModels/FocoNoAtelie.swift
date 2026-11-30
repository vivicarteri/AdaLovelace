import SwiftUI

enum FocoNoAtelie {
    static func aguardar(reduzirMovimento: Bool, foco: AccessibilityFocusState<Bool>.Binding) async {
        if !reduzirMovimento { try? await Task.sleep(for: .seconds(1.6)) }
        guard !Task.isCancelled else { return }
        foco.wrappedValue = true
    }
}
