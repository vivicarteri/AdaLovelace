import Foundation
import Combine
import OSLog
#if os(iOS)
import CoreMotion
import UIKit
#endif

final class Movimento: ObservableObject {
    static let anguloDaInclinacaoMaxima: Double = .pi / 2

    @Published private(set) var invertido = false

    private(set) var angulo: Double = 0

    private(set) var anguloLento: Double = 0

    var inclinacao: Double {
        min(1, abs(angulo) / Movimento.anguloDaInclinacaoMaxima)
    }

    static let mexidaMinima: Double = 0.03

    private(set) var mexeuEm = Date()

    private(set) var sacudiuEm = Date.distantPast

    static let mexidaRapida: Double = 0.02

    #if os(iOS)
    private static let gravidadeMinimaParaApagar = -cos(135 * Double.pi / 180)
    private let log = Logger(subsystem: Bundle.main.bundleIdentifier ?? "AdaLovelace", category: "Movimento")
    private var topoDeReferencia: (x: Double, y: Double)?
    private let manager = CMMotionManager()
    private var mudouEm: Date?
    private var gravidadeDeReferencia: CMAcceleration?
    private var gravidadeAnterior: CMAcceleration?
    #endif

    func iniciar() {
        #if os(iOS)
        guard manager.isDeviceMotionAvailable, !manager.isDeviceMotionActive else { return }
        mexeuEm = Date()
        mudouEm = nil
        invertido = false
        gravidadeDeReferencia = nil
        gravidadeAnterior = nil
        manager.deviceMotionUpdateInterval = 1.0 / 30.0

        manager.startDeviceMotionUpdates(to: .main) { [weak self] dados, erro in
            guard let self else { return }
            if let erro {
                self.log.error("Falha ao ler sensores de movimento: \(erro.localizedDescription)")
                return
            }
            guard let g = dados?.gravity else { return }

            let tela = Movimento.orientacaoDaTela()
            let cru = atan2(-g.x, -g.y) - Movimento.giroDaTela(tela)

            let planar = (g.x * g.x + g.y * g.y).squareRoot()
            let firmeza = Movimento.suave((planar - 0.2) / 0.3)
            let alvo = Movimento.aproximar(de: 0, para: cru, passo: firmeza)

            self.angulo = Movimento.aproximar(de: self.angulo, para: alvo, passo: 0.2)
            self.anguloLento = Movimento.aproximar(de: self.anguloLento, para: self.angulo, passo: 0.008)

            if let anterior = self.gravidadeAnterior {
                let dx = g.x - anterior.x, dy = g.y - anterior.y, dz = g.z - anterior.z
                if (dx * dx + dy * dy + dz * dz).squareRoot() >= Movimento.mexidaRapida {
                    self.sacudiuEm = Date()
                }
            }
            self.gravidadeAnterior = g

            if let ref = self.gravidadeDeReferencia {
                let dx = g.x - ref.x, dy = g.y - ref.y, dz = g.z - ref.z
                if (dx * dx + dy * dy + dz * dz).squareRoot() >= Movimento.mexidaMinima {
                    self.gravidadeDeReferencia = g
                    self.mexeuEm = Date()
                }
            } else {
                self.gravidadeDeReferencia = g
            }

            let topoAtual = Movimento.topoDaTela(tela)
            if let ref = self.topoDeReferencia {
                let ortogonal = abs(ref.x * topoAtual.x + ref.y * topoAtual.y) < 0.1
                let emPeNaNovaOrientacao = (g.x * topoAtual.x + g.y * topoAtual.y) < -0.75
                if ortogonal && emPeNaNovaOrientacao {
                    self.topoDeReferencia = topoAtual
                }
            }

            let topo = self.topoDeReferencia ?? topoAtual
            let estaInvertido = g.x * topo.x + g.y * topo.y > Movimento.gravidadeMinimaParaApagar

            if estaInvertido != self.invertido {
                if self.mudouEm == nil { self.mudouEm = Date() }
                if let mudouEm = self.mudouEm, Date().timeIntervalSince(mudouEm) > 0.5 {
                    self.invertido = estaInvertido
                    self.mudouEm = nil
                }
            } else {
                self.mudouEm = nil
            }
        }
        #endif
    }

    func fixarReferencia() {
        #if os(iOS)
        topoDeReferencia = Movimento.topoDaTela(Movimento.orientacaoDaTela())
        mudouEm = nil
        #endif
    }

    func soltarReferencia() {
        #if os(iOS)
        topoDeReferencia = nil
        mudouEm = nil
        #endif
    }

    func zerar() {
        angulo = 0
        anguloLento = 0
        invertido = false
        #if os(iOS)
        mudouEm = nil
        #endif
    }

    func parar() {
        #if os(iOS)
        manager.stopDeviceMotionUpdates()
        mudouEm = nil
        #endif
    }

    static func suave(_ x: Double) -> Double {
        let t = min(1, max(0, x))
        return t * t * (3 - 2 * t)
    }

    static func aproximar(de atual: Double, para alvo: Double, passo: Double) -> Double {
        var diferenca = (alvo - atual).truncatingRemainder(dividingBy: 2 * .pi)
        if diferenca > .pi { diferenca -= 2 * .pi }
        if diferenca < -.pi { diferenca += 2 * .pi }

        var novo = (atual + diferenca * passo).truncatingRemainder(dividingBy: 2 * .pi)
        if novo > .pi { novo -= 2 * .pi }
        if novo < -.pi { novo += 2 * .pi }
        return novo
    }

    #if os(iOS)
    private static func orientacaoDaTela() -> UIInterfaceOrientation {
        let cenas = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let ativa = cenas.first { $0.activationState == .foregroundActive } ?? cenas.first
        return ativa?.effectiveGeometry.interfaceOrientation ?? .portrait
    }

    private static func giroDaTela(_ o: UIInterfaceOrientation) -> Double {
        switch o {
        case .landscapeLeft: return -.pi / 2
        case .landscapeRight: return .pi / 2
        case .portraitUpsideDown: return .pi
        default: return 0
        }
    }

    private static func topoDaTela(_ o: UIInterfaceOrientation) -> (x: Double, y: Double) {
        switch o {
        case .landscapeLeft: return (-1, 0)
        case .landscapeRight: return (1, 0)
        case .portraitUpsideDown: return (0, -1)
        default: return (0, 1)
        }
    }
    #endif
}
