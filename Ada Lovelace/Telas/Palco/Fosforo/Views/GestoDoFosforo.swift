import SwiftUI

struct GestoDoFosforo {
    let aoArrastar: (DragGesture.Value) -> Void
    let aoSoltar: (DragGesture.Value) -> Void

    var gesto: some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .named("palco"))
            .onChanged(aoArrastar)
            .onEnded(aoSoltar)
    }
}
