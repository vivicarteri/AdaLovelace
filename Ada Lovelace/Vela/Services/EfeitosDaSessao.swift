import SwiftUI

final class EfeitosDaSessao {
    private let haptics: Haptics
    private let movimento: Movimento

    init(haptics: Haptics, movimento: Movimento) {
        self.haptics = haptics
        self.movimento = movimento
    }

    static let descansoDaVibracao: TimeInterval = 15

    static let mudancaMinimaDaChama: Double = 0.02

    private var chamaVibrando = false
    private var ultimaInclinacaoEnviada: Double = -1
    private var chamaLigadaEm = Date.distantPast

    static let intervaloEntreBatidas: Double = 0.1
    private var batidasAgendadas: [Date] = []

    func agendarBatidas(_ enfeites: [Enfeite], posicao: Double) {
        let agora = Date()
        batidasAgendadas.removeAll { $0 < agora }
        let fracaoDaVela = GeometriaVela.alturaCheia(posicao: posicao, alturaMaxima: 1)
        let quedas = enfeites.map { e -> (forca: Double, tempo: Double) in
            let distancia = CGFloat(e.altura) * fracaoDaVela
            return (e.altura * (0.5 + 0.5 * posicao),
                    QuedaDoEnfeite.tempo(distancia: distancia, alturaMaxima: 1))
        }.sorted { $0.tempo < $1.tempo }
        for queda in quedas {
            var quando = agora.addingTimeInterval(queda.tempo)
            while let perto = batidasAgendadas.first(where: {
                abs($0.timeIntervalSince(quando)) < Self.intervaloEntreBatidas
            }) {
                quando = perto.addingTimeInterval(Self.intervaloEntreBatidas)
            }
            batidasAgendadas.append(quando)
            haptics.prego(forca: Float(queda.forca), depois: quando.timeIntervalSince(agora))
        }
    }

    func ligarVibracaoDaChama() {
        chamaLigadaEm = Date()
        chamaVibrando = true
        ultimaInclinacaoEnviada = movimento.inclinacao
        haptics.iniciarChama()
        haptics.atualizarChama(inclinacao: Float(movimento.inclinacao))
    }

    func desligarVibracaoDaChama() {
        chamaVibrando = false
        ultimaInclinacaoEnviada = -1
        haptics.pararChama()
    }

    func cuidarDaVibracaoDaChama(agora: Date) {
        let ultimaMexida = max(movimento.mexeuEm, chamaLigadaEm)
        let deveVibrar = agora.timeIntervalSince(ultimaMexida) < Self.descansoDaVibracao

        if deveVibrar && !chamaVibrando {
            chamaVibrando = true
            ultimaInclinacaoEnviada = -1
            haptics.iniciarChama()
        } else if !deveVibrar && chamaVibrando {
            chamaVibrando = false
            ultimaInclinacaoEnviada = -1
            haptics.pararChama()
        }

        guard chamaVibrando else { return }
        let inclinacao = movimento.inclinacao
        if abs(inclinacao - ultimaInclinacaoEnviada) >= Self.mudancaMinimaDaChama {
            ultimaInclinacaoEnviada = inclinacao
            haptics.atualizarChama(inclinacao: Float(inclinacao))
        }
    }

    func anunciar(_ texto: String) {
        AccessibilityNotification.Announcement(texto).post()
    }
}
