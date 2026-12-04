#if os(iOS)
import AVFoundation
import Foundation
import OSLog

nonisolated final class SonsHapticos: @unchecked Sendable {
    private let fila = DispatchQueue(label: "AdaLovelace.SonsHapticos")
    private let log = Logger(subsystem: Bundle.main.bundleIdentifier ?? "AdaLovelace", category: "SonsHapticos")
    private var dadosDoPrego: Data?
    private var sonsSemVibracao: [String: AVAudioPlayer] = [:]
    private var sonsAgendados: [UUID: AVAudioPlayer] = [:]

    func preparar(incluirSonsSemVibracao: Bool) {
        fila.async { [self] in
            if let url = Bundle.main.url(forResource: "Prego", withExtension: "wav") {
                do {
                    dadosDoPrego = try Data(contentsOf: url)
                } catch {
                    log.error("Erro ao carregar Prego.wav: \(error.localizedDescription)")
                }
            } else {
                log.error("Prego.wav ausente no bundle.")
            }

            guard incluirSonsSemVibracao else { return }
            for nome in ["Acender", "Apagar", "Fim"] {
                guard let url = Bundle.main.url(forResource: nome, withExtension: "wav"),
                      let player = try? AVAudioPlayer(contentsOf: url) else { continue }
                player.prepareToPlay()
                sonsSemVibracao[nome] = player
            }
        }
    }

    func tocarSemVibracao(_ nome: String, volume: Float) {
        guard volume > 0 else { return }
        fila.async { [self] in
            guard let player = sonsSemVibracao[nome] else { return }
            player.stop()
            player.currentTime = 0
            player.volume = max(0, min(1, volume))
            player.play()
        }
    }

    func tocarPrego(volume: Float, depois atraso: TimeInterval) {
        let instanteDoImpacto = ProcessInfo.processInfo.systemUptime + max(0, atraso)
        fila.async { [self] in
            guard let dadosDoPrego, let player = try? AVAudioPlayer(data: dadosDoPrego) else { return }
            player.volume = max(0, min(1, volume))
            player.prepareToPlay()
            let espera = max(0, instanteDoImpacto - ProcessInfo.processInfo.systemUptime)
            let tocou = espera > 0 ? player.play(atTime: player.deviceCurrentTime + espera) : player.play()
            guard tocou else { return }

            let id = UUID()
            sonsAgendados[id] = player
            fila.asyncAfter(deadline: .now() + espera + player.duration + 0.2) { [weak self] in
                self?.sonsAgendados.removeValue(forKey: id)
            }
        }
    }
}
#endif
