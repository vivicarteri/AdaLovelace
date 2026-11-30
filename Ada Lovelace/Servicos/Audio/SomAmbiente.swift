import Foundation
import AVFoundation
import OSLog

final class SomAmbiente {
    private var observadorInterrupcao: NSObjectProtocol?

    let pavio = SomDoPavio()

    init() {
        #if os(iOS)
        observadorInterrupcao = NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: AVAudioSession.sharedInstance(),
            queue: .main
        ) { [weak self] notificacao in
            let tipoRaw = notificacao.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
            Task { @MainActor [weak self] in
                guard let self, let tipoRaw,
                      let tipo = AVAudioSession.InterruptionType(rawValue: tipoRaw) else { return }
                if tipo == .ended {
                    self.pavio.religar()
                }
            }
        }
        #endif
    }

    deinit {
        if let observadorInterrupcao {
            NotificationCenter.default.removeObserver(observadorInterrupcao)
        }
    }

    func pararTudo() {
        pavio.parar()
    }
}
