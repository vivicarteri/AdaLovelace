import SwiftUI
import TipKit

@MainActor
@Observable
final class AtelieViewModel {
    let haptics: Haptics
    var reduzirMovimento = false

    var rascunho: VelaConfig
    let original: VelaConfig
    var confirmarSaida = false

    var arrastando: EnfeiteEmArraste?

    var alfinetePulando: Int?
    static let alturaDoPulinho: CGFloat = 8
    var almofadaPulando: Int?

    var vagasVoltando: [Int: Bool] = [:]
    static let distanciaDaEntrada: CGFloat = 30

    var dicas = TipGroup(.firstAvailable) { DicaArrastarAlfinete() }

    var vagasUsadas: Set<Int>

    init(config: VelaConfig, haptics: Haptics) {
        self.haptics = haptics
        rascunho = config
        original = config
        vagasUsadas = Self.vagasOcupadas(por: config)
    }

    func solicitarSaida(_ fechar: () -> Void) {
        if rascunho == original { fechar() } else { confirmarSaida = true }
    }

    func confirmar(_ entregar: (VelaConfig) -> Void) {
        haptics.tique()
        entregar(rascunho)
    }

    func definirVoiceOver(_ ligado: Bool) {
        DicaArrastarAlfinete.voiceOverLigado = ligado
    }

    func ajustarDuracao(_ direcao: AccessibilityAdjustmentDirection) {
        let passo = DescricaoDaDuracao.passoDoVoiceOver
        switch direcao {
        case .increment: mudarDuracao(rascunho.minutos + passo)
        case .decrement: mudarDuracao(rascunho.minutos - passo)
        @unknown default: break
        }
    }

    func ajustarTamanho(na altura: CGFloat, layout: LayoutAtelie) {
        let fracao = (layout.baseY - altura + layout.pavio) / layout.alturaMaxima
        mudarTamanho(Double((fracao - 0.35) / 0.65))
    }
}
