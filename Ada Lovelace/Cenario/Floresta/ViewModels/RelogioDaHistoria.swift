import SwiftUI

@MainActor
enum RelogioDaHistoria {
    static var ciclo: Double { Floresta.agenda.fim }

    private static var acumulado: TimeInterval = 0
    private static var acesaDesde: Date?
    #if DEBUG
    private static var velocidade: Double = 1
    #else
    private static let velocidade: Double = 1
    #endif

    static func acender(agora: Date = Date()) {
        guard acesaDesde == nil else { return }
        #if DEBUG
        atualizarVelocidadeDeTeste(agora: agora)
        #endif
        acesaDesde = agora
    }

    static func pausar(agora: Date = Date()) {
        guard acesaDesde != nil else { return }
        acumulado = tempo(em: agora)
        acesaDesde = nil
    }

    static func zerar() {
        acumulado = 0
        acesaDesde = nil
    }

    static func tempo(em data: Date) -> Double {
        let decorrido = acesaDesde.map { max(0, data.timeIntervalSince($0)) } ?? 0
        return acumulado + decorrido * velocidade
    }

    #if DEBUG
    static func atualizarVelocidadeDeTeste(agora: Date = Date()) {
        let padrao = UserDefaults.standard
        let novaVelocidade = padrao.bool(forKey: Chaves.acelerarCenario)
            ? min(20, max(2, padrao.double(forKey: Chaves.velocidadeDoCenario)))
            : 1
        guard novaVelocidade != velocidade else { return }

        if acesaDesde != nil {
            acumulado = tempo(em: agora)
            acesaDesde = agora
        }
        velocidade = novaVelocidade
    }
    #endif
}
