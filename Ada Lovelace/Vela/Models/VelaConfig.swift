import Foundation
import CoreGraphics

struct VelaConfig: Codable, Equatable {
    var posicaoSlider: Double = 0.4
    var enfeites: [Enfeite] = []
    var marcas: [Marca] = []

    static let minimoMinutos = 10.0
    static let maximoMinutos = 180.0
    static let limitePorTipo = 6
    static let faixaPermitida = 0.06...0.94

    static func minutos(para posicao: Double) -> Int {
        let p = max(0, min(1, posicao))
        let bruto = minimoMinutos * pow(maximoMinutos / minimoMinutos, p)
        return Int((bruto / 5).rounded()) * 5
    }

    var minutos: Int { VelaConfig.minutos(para: posicaoSlider) }
    var duracao: TimeInterval { Double(minutos) * 60 }

    func topoDaCera(progresso: Double) -> Double {
        let alturaDaVelaNaArte = Double(GeometriaVela.alturaCheia(posicao: posicaoSlider,
                                                                  alturaMaxima: ArteVela.alturaMaxima))
        return 1 - progresso - Double(ArteVela.pavio) / alturaDaVelaNaArte
    }

    func caiu(_ enfeite: Enfeite, progresso: Double) -> Bool {
        enfeite.altura >= topoDaCera(progresso: progresso)
    }

    func quantos(_ tipo: TipoEnfeite) -> Int {
        enfeites.filter { $0.tipo == tipo }.count
    }

    func sobram(_ tipo: TipoEnfeite) -> Int {
        VelaConfig.limitePorTipo - quantos(tipo)
    }

    func acomodar(_ tipo: TipoEnfeite, altura: Double, lado: Double, tamanho: TamanhoEnfeite,
                  distanciaMaxima: Double? = nil) -> Double? {
        guard sobram(tipo) > 0 else { return nil }
        let faixa = VelaConfig.faixaPermitida
        let vizinhos = enfeites.filter { ($0.lado < 0) == (lado < 0) }

        var candidatos = [altura]
        for v in vizinhos {
            candidatos.append(v.altura + tamanho.acima(v.tipo) + tamanho.abaixo(tipo))
            candidatos.append(v.altura - tamanho.abaixo(v.tipo) - tamanho.acima(tipo))
        }

        let folga = 0.0001
        return candidatos
            .map { min(max($0, faixa.lowerBound), faixa.upperBound) }
            .filter { lugar in
                vizinhos.allSatisfy { v in
                    if lugar >= v.altura {
                        return lugar - v.altura >= tamanho.abaixo(tipo) + tamanho.acima(v.tipo) - folga
                    } else {
                        return v.altura - lugar >= tamanho.abaixo(v.tipo) + tamanho.acima(tipo) - folga
                    }
                }
            }
            .filter { lugar in distanciaMaxima.map { abs(lugar - altura) <= $0 } ?? true }
            .min { abs($0 - altura) < abs($1 - altura) }
    }

    func primeiroLugarLivre(_ tipo: TipoEnfeite, lado: Double, tamanho: TamanhoEnfeite) -> Double? {
        acomodar(tipo, altura: VelaConfig.faixaPermitida.upperBound, lado: lado, tamanho: tamanho)
    }
}

struct TamanhoEnfeite {
    var alfineteAcima: Double
    var alfineteAbaixo: Double
    var penduricalhoAcima: Double
    var penduricalhoAbaixo: Double

    func acima(_ tipo: TipoEnfeite) -> Double {
        tipo == .alfinete ? alfineteAcima : penduricalhoAcima
    }

    func abaixo(_ tipo: TipoEnfeite) -> Double {
        tipo == .alfinete ? alfineteAbaixo : penduricalhoAbaixo
    }
}
