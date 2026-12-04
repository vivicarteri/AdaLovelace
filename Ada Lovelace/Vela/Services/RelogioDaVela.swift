import Foundation
import Combine

final class RelogioDaVela {
    private var relogio: AnyCancellable?

    func atualizar(ativo: Bool, tique: @escaping () -> Void) {
        if ativo {
            guard relogio == nil else { return }
            relogio = Timer.publish(every: 0.1, on: .main, in: .common)
                .autoconnect()
                .sink { _ in tique() }
        } else if let antigo = relogio {
            relogio = nil
            DispatchQueue.main.async { antigo.cancel() }
        }
    }
}
