import SwiftUI

struct GestoDeZoomDoPalco {
    let aoTerminar: (MagnifyGesture.Value) -> Void

    var gesto: some Gesture {
        MagnifyGesture().onEnded(aoTerminar)
    }
}
