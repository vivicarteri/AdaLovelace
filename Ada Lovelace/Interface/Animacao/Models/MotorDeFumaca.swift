import SwiftUI

struct PontoDeFumaca {
    var posicao: CGPoint
    var velocidade: CGVector
    let nascimento: Double
    let forca: Double
}

final class FioDeFumaca {
    var pontos: [PontoDeFumaca] = []
    let semente: Double
    let largura: CGFloat
    let alargamento: CGFloat
    let subida: CGFloat
    let turbulencia: CGFloat
    let vida: Double
    let desvio: CGVector
    let comeco: Double
    let duracao: Double?
    let forcaInicial: Double, forcaFinal: Double
    var emitindo = true
    var proximaEmissao: Double

    init(semente: Double, largura: CGFloat, alargamento: CGFloat, subida: CGFloat, turbulencia: CGFloat,
         vida: Double, desvio: CGVector = .zero, comeco: Double, duracao: Double?,
         forcaInicial: Double, forcaFinal: Double) {
        self.semente = semente
        self.largura = largura
        self.alargamento = alargamento
        self.subida = subida
        self.turbulencia = turbulencia
        self.vida = vida
        self.desvio = desvio
        self.comeco = comeco
        self.duracao = duracao
        self.forcaInicial = forcaInicial
        self.forcaFinal = forcaFinal
        self.proximaEmissao = comeco
    }

    func forca(em t: Double) -> Double {
        guard let duracao, duracao > 0 else { return forcaInicial }
        let k = min(1, max(0, (t - comeco) / duracao))
        return forcaInicial + (forcaFinal - forcaInicial) * k
    }
}

@MainActor
@Observable
final class MotorDeFumaca {
    static let pontosPorSegundo: Double = 45
    static let empuxo: CGFloat = 30
    static let arrasto: CGFloat = 1.1
    static let heranca: CGFloat = 0.3
    static let tempoAteOndular: Double = 0.45

    private(set) var emCena = false

    @ObservationIgnored var escala: CGFloat = 1
    @ObservationIgnored var reduzirMovimento = false
    @ObservationIgnored private(set) var fios: [FioDeFumaca] = []
    @ObservationIgnored private var fonte: CGPoint?
    @ObservationIgnored private var fonteDaUltimaEmissao: CGPoint?
    @ObservationIgnored private var ultimaMexida: (ponto: CGPoint, t: Double)?
    @ObservationIgnored private var velocidadeDaFonte: CGVector = .zero
    @ObservationIgnored private(set) var agora: Double = 0
    @ObservationIgnored private var avisandoQueAcabou = false

    private static func relogio() -> Double { Date().timeIntervalSinceReferenceDate }

    func mover(para ponto: CGPoint) {
        let t = Self.relogio()
        if let ultima = ultimaMexida, t - ultima.t > 0.001 {
            let dt = CGFloat(t - ultima.t)
            let instantanea = CGVector(dx: (ponto.x - ultima.ponto.x) / dt, dy: (ponto.y - ultima.ponto.y) / dt)
            let peso = min(1, dt / 0.06)
            velocidadeDaFonte.dx += (instantanea.dx - velocidadeDaFonte.dx) * peso
            velocidadeDaFonte.dy += (instantanea.dy - velocidadeDaFonte.dy) * peso
        }
        ultimaMexida = (ponto, t)
        fonte = ponto
    }

    func baforada(fio duracaoDoFio: Double?, forcaDoFio: Double, intensidade: CGFloat = 1) {
        let t = Self.relogio()
        agora = max(agora, t)
        fonteDaUltimaEmissao = nil
        if reduzirMovimento {
            fios.append(FioDeFumaca(semente: .random(in: 0...100), largura: 6 * intensidade, alargamento: 6,
                                    subida: 4, turbulencia: 0, vida: 1.6, comeco: t, duracao: 0.5,
                                    forcaInicial: 0.35, forcaFinal: 0))
        } else {
            let quantos = intensidade >= 1 ? 3 : 2
            for i in 0..<quantos {
                let lado = CGFloat(i) - CGFloat(quantos - 1) / 2
                fios.append(FioDeFumaca(semente: .random(in: 0...100),
                                        largura: 3 * intensidade, alargamento: 14 * intensidade,
                                        subida: 75 * intensidade, turbulencia: 1.5,
                                        vida: 2.2, desvio: CGVector(dx: lado * 1.6, dy: 0),
                                        comeco: t, duracao: 0.7,
                                        forcaInicial: 0.5, forcaFinal: 0))
            }
            fios.append(FioDeFumaca(semente: .random(in: 0...100), largura: 1.3, alargamento: 8,
                                    subida: 45, turbulencia: 1, vida: 3,
                                    comeco: t, duracao: duracaoDoFio,
                                    forcaInicial: forcaDoFio, forcaFinal: duracaoDoFio == nil ? forcaDoFio : 0))
        }
        emCena = true
    }

    static let duracaoDoFiozinho: Double = 0.8
    static let vidaDoFiozinho: Double = 1.3

    func fiozinho() {
        let t = Self.relogio()
        agora = max(agora, t)
        fonteDaUltimaEmissao = nil
        if reduzirMovimento {
            fios.append(FioDeFumaca(semente: .random(in: 0...100), largura: 4, alargamento: 4,
                                    subida: 3, turbulencia: 0, vida: 1.3, comeco: t, duracao: 0.4,
                                    forcaInicial: 0.3, forcaFinal: 0))
        } else {
            fios.append(FioDeFumaca(semente: .random(in: 0...100), largura: 1.2, alargamento: 7,
                                    subida: 40, turbulencia: 1, vida: Self.vidaDoFiozinho,
                                    comeco: t, duracao: Self.duracaoDoFiozinho,
                                    forcaInicial: 0.55, forcaFinal: 0))
        }
        emCena = true
    }

    func pararDeSoltar() {
        for fio in fios { fio.emitindo = false }
    }

    func avancar(ate t: Double) {
        let dt = min(1.0 / 20, max(0, t - agora))
        agora = max(agora, t)
        guard dt > 0 else { return }
        let u = escala

        for fio in fios {
            let ondula = reduzirMovimento ? 0 : fio.turbulencia
            for i in fio.pontos.indices {
                var p = fio.pontos[i]
                let idade = t - p.nascimento
                let solta = CGFloat(min(1, idade / Self.tempoAteOndular))
                let vento = Self.vento(p.posicao, t, fio.semente, u) * ondula * solta * 60 * u
                let empuxo = reduzirMovimento ? 0 : Self.empuxo * u
                let freio = exp(-Self.arrasto * CGFloat(dt))
                p.velocidade.dx = p.velocidade.dx * freio + vento * CGFloat(dt)
                p.velocidade.dy = p.velocidade.dy * freio - empuxo * CGFloat(dt)
                p.posicao.x += p.velocidade.dx * CGFloat(dt)
                p.posicao.y += p.velocidade.dy * CGFloat(dt)
                fio.pontos[i] = p
            }
            while let primeiro = fio.pontos.first, t - primeiro.nascimento > fio.vida {
                fio.pontos.removeFirst()
            }

            if let duracao = fio.duracao, t > fio.comeco + duracao { fio.emitindo = false }
            guard fio.emitindo, let fonte else { continue }
            let desvio = CGVector(dx: fio.desvio.dx * u, dy: fio.desvio.dy * u)
            let origem = CGPoint(x: fonte.x + desvio.dx, y: fonte.y + desvio.dy)
            let anterior = fonteDaUltimaEmissao.map { CGPoint(x: $0.x + desvio.dx, y: $0.y + desvio.dy) } ?? origem
            let intervalo = 1 / Self.pontosPorSegundo
            guard fio.proximaEmissao <= t else { continue }
            let quantos = min(6, Int((t - fio.proximaEmissao) / intervalo) + 1)
            let herdada = reduzirMovimento ? .zero : CGVector(dx: velocidadeDaFonte.dx * Self.heranca,
                                                              dy: velocidadeDaFonte.dy * Self.heranca)
            for j in 0..<quantos {
                let k = CGFloat(j + 1) / CGFloat(quantos)
                let lugar = CGPoint(x: anterior.x + (origem.x - anterior.x) * k,
                                    y: anterior.y + (origem.y - anterior.y) * k)
                fio.pontos.append(PontoDeFumaca(posicao: lugar,
                                                velocidade: CGVector(dx: herdada.dx, dy: herdada.dy - fio.subida * u),
                                                nascimento: fio.proximaEmissao,
                                                forca: fio.forca(em: fio.proximaEmissao)))
                fio.proximaEmissao += intervalo
            }
            if fio.proximaEmissao < t { fio.proximaEmissao = t }
        }
        if let fonte { fonteDaUltimaEmissao = fonte }

        fios.removeAll { !$0.emitindo && $0.pontos.isEmpty }
        if fios.isEmpty && emCena && !avisandoQueAcabou {
            avisandoQueAcabou = true
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.avisandoQueAcabou = false
                if self.fios.isEmpty { self.emCena = false }
            }
        }
    }

    private static func vento(_ p: CGPoint, _ t: Double, _ s: Double, _ u: CGFloat) -> CGFloat {
        let y = Double(p.y / max(u, 0.01)), x = Double(p.x / max(u, 0.01))
        let onda = sin(y * 0.055 + t * 1.3 + s)
            + 0.6 * sin(y * 0.13 - t * 2.1 + s * 1.7)
            + 0.35 * sin(x * 0.09 + y * 0.05 + t * 2.9 + s * 2.3)
        return CGFloat(onda)
    }
}

