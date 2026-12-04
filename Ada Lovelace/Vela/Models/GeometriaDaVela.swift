import SwiftUI

enum GeometriaVela {
    static func alturaCheia(posicao: Double, alturaMaxima: CGFloat) -> CGFloat {
        alturaMaxima * (0.35 + 0.65 * CGFloat(max(0, min(1, posicao))))
    }
}

extension GeometriaVela {
    static func espacoChama(largura: CGFloat) -> CGFloat { largura * 1.8 }

    static func centroDaChama(largura: CGFloat) -> CGPoint {
        let usa = arteExiste("velaCorpo")
        let s = largura / ArteVela.largura
        let altura = usa ? ArteVela.chamaAltura * s : largura * 1.2
        return CGPoint(x: usa ? ArteVela.chamaDesvioX * s : 0,
                       y: (usa ? ArteVela.chamaDentro * s : -largura * 0.12) - altura / 2)
    }

    static func alturaDaChama(largura: CGFloat) -> CGFloat {
        arteExiste("velaCorpo") ? ArteVela.chamaAltura * largura / ArteVela.largura : largura * 1.2
    }

    static func bordaDaCera(lado: Double, altura h: CGFloat, largura: CGFloat, alturaCera: CGFloat) -> CGFloat {
        let sinal: CGFloat = lado < 0 ? -1 : 1
        guard arteExiste("velaCorpo") else { return sinal * largura / 2 }
        let reserva = sinal * largura * 0.42
        let s = largura / ArteVela.largura
        let pixelParaPonto = ArteVela.k * s
        let topo = (ArteVela.topoBaixo - ArteVela.corpoTopo) * s
        let inteiro = (ArteVela.corpoBaixo - ArteVela.corpoTopo) * s
        let liso = (ArteVela.corpoBaixo - ArteVela.topoBaixo) * s
        let escondido = ArteVela.escondido * s
        let distanciaDoTopo = alturaCera - h

        if distanciaDoTopo < topo {
            guard let linhas = PerfilDaVela.topo,
                  let px = PerfilDaVela.borda(linhas, fracao: max(0, distanciaDoTopo) / topo, lado: lado)
            else { return reserva }
            return px * pixelParaPonto
        }
        let corpo = max(1, alturaCera + escondido - topo)
        let alturaDesenho = liso > 0 ? corpo * inteiro / liso : corpo
        let y = (distanciaDoTopo - topo) + (alturaDesenho - corpo)
        guard let linhas = PerfilDaVela.corpo,
              let px = PerfilDaVela.borda(linhas, fracao: y / alturaDesenho, lado: lado)
        else { return reserva }
        return px * pixelParaPonto
    }

    static func meioDoEnfeite(_ tipo: TipoEnfeite, estilo: Int, lado: Double, altura h: CGFloat,
                              largura: CGFloat, alturaCera: CGFloat) -> CGPoint {
        let borda = bordaDaCera(lado: lado, altura: h, largura: largura, alturaCera: alturaCera)
        let tamanho = MedidasDoEnfeite.tamanho(tipo, estilo: estilo, largura: largura)
        let ponta = MedidasDoEnfeite.ponta(tipo, estilo: estilo, largura: largura)
        let enterrado = MedidasDoEnfeite.enterrado(tipo, estilo: estilo, largura: largura)
        let daPontaAoMeio = ponta.x - tamanho.width / 2
        let x = lado < 0
            ? borda + enterrado - daPontaAoMeio
            : borda - enterrado + daPontaAoMeio
        return CGPoint(x: x, y: tamanho.height / 2 - ponta.y)
    }
}
