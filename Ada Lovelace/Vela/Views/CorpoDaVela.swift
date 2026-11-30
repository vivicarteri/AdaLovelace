import SwiftUI

struct CorpoDaVela: View {
    let largura: CGFloat
    let altura: CGFloat
    let progresso: Double
    let acesa: Bool
    let destaque: Bool

    private var escalaArte: CGFloat { largura / ArteVela.largura }

    var body: some View {
        if arteExiste("velaCorpo") {
            corpoComArte
                .shadow(color: .black.opacity(destaque ? 0.45 : 0), radius: largura * 0.1)
        } else {
            ZStack(alignment: .top) {
                RoundedRectangle(cornerRadius: largura * 0.08)
                    .fill(Color("cera"))
                    .overlay(RoundedRectangle(cornerRadius: largura * 0.08).stroke(Color("tinta"), lineWidth: 2))
                Escorridos(largura: largura)
                    .frame(height: min(altura, largura * 0.7))
            }
            .frame(width: largura, height: altura)
        }
    }

    private var corpoComArte: some View {
        let s = escalaArte
        let larguraDesenho = ArteVela.larguraDesenho * s
        let escondido = ArteVela.escondido * s
        let topo = (ArteVela.topoBaixo - ArteVela.corpoTopo) * s
        let inteiro = (ArteVela.corpoBaixo - ArteVela.corpoTopo) * s
        let liso = (ArteVela.corpoBaixo - ArteVela.topoBaixo) * s

        let visivel = altura + escondido
        let corpo = max(0, visivel - topo)
        let alturaDesenho = liso > 0 ? corpo * inteiro / liso : 0

        return VStack(spacing: 0) {
            if arteExiste(QuadrosDaCera.nomes[0]) {
                Image("velaCorpo")
                    .resizable()
                    .frame(width: larguraDesenho, height: inteiro)
                    .frame(width: larguraDesenho, height: topo, alignment: .top)
                    .clipped()
            } else {
                Image("velaTopo")
                    .resizable()
                    .frame(width: larguraDesenho, height: topo)
            }
            if corpo > 0 {
                Image("velaCorpo")
                    .resizable()
                    .frame(width: larguraDesenho, height: alturaDesenho)
                    .frame(width: larguraDesenho, height: corpo, alignment: .bottom)
                    .clipped()
            }
        }
        .overlay(alignment: .top) {
            if arteExiste(QuadrosDaCera.nomes[0]) {
                CeraView(progresso: progresso, acesa: acesa, escala: ArteVela.k * s,
                         fim: visivel / (ArteVela.k * s))
                    .frame(width: ArteVela.ceraLargura * s, height: ArteVela.ceraAltura * s)
                    .frame(width: larguraDesenho, height: 0, alignment: .top)
            }
        }
        .frame(width: larguraDesenho, height: visivel, alignment: .top)
        .mask { Rectangle().frame(width: larguraDesenho * 2) }
        .offset(y: escondido)
    }
}

private struct Escorridos: View {
    var largura: CGFloat
    var body: some View {
        HStack(alignment: .top, spacing: largura * 0.12) {
            ForEach([0.55, 0.3, 0.75, 0.4], id: \.self) { comprimento in
                Capsule()
                    .stroke(Color("tinta").opacity(0.6), lineWidth: 1.5)
                    .frame(width: largura * 0.1, height: largura * CGFloat(comprimento))
            }
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .clipped()
    }
}

#Preview("Provisório: Escorridos", traits: .sizeThatFitsLayout) {
    Escorridos(largura: 80)
        .frame(width: 80, height: 56)
        .background(Color("cera"))
        .padding(30)
        .background(Color("fundoEscuro"))
}
