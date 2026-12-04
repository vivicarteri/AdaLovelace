import SwiftUI

struct QuadroDaPecaView: View {
    let peca: PecaAnimada
    let tamanho: CGSize
    let tempo: Double
    let sombra: Bool

    var body: some View {
        let q = peca.quadro(t: tempo)
        let ex = tamanho.width / peca.peca.width
        let ey = tamanho.height / peca.peca.height
        let p = peca.pedaco
        return ZStack(alignment: .topLeading) {
            if peca.nome == CenarioNovo.sol.nome {
                Image("cenarioSolHelices")
                    .resizable()
                    .frame(width: tamanho.width, height: tamanho.height)
                    .rotationEffect(.degrees(-360 * tempo.truncatingRemainder(dividingBy: 40) / 40),
                                    anchor: UnitPoint(x: 0.4711, y: 0.4819))
            }
            Image(peca.nome)
                .resizable()
                .frame(width: tamanho.width, height: tamanho.height)
            if q > 0 && !sombra {
                Image("\(peca.nome)_\(q)")
                    .resizable()
                    .frame(width: p.width * ex, height: p.height * ey)
                    .offset(x: (p.minX - peca.peca.minX) * ex,
                            y: (p.minY - peca.peca.minY) * ey)
            }
        }
        .colorMultiply(sombra ? .black : .white)
    }
}
// olha eu aqui
