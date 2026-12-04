import SwiftUI

struct EnfeiteView: View {
    var tipo: TipoEnfeite
    var lado: Double = 1
    var largura: CGFloat
    var estilo: Int = 0

    var body: some View {
        let haste = largura * 0.55
        let tamanho = MedidasDoEnfeite.tamanho(tipo, estilo: estilo, largura: largura)
        Group {
            switch tipo {
            case .alfinete:
                if MedidasDoEnfeite.usaArte {
                    Image("alfinete\(((estilo % 3) + 3) % 3 + 1)")
                        .resizable()
                        .frame(width: tamanho.width, height: tamanho.height)
                } else {
                    HStack(spacing: 0) {
                        Circle().fill(Color("cortina")).frame(width: 10, height: 10)
                        Capsule().fill(Color("tinta").opacity(0.8)).frame(width: haste, height: 2)
                    }
                    .frame(width: tamanho.width, height: tamanho.height)
                }
            case .penduricalho:
                Arte("penduricalho") {
                    VStack(spacing: 0) {
                        HStack(spacing: 0) {
                            Circle().fill(Color("dourado")).frame(width: 7, height: 7)
                            Capsule().fill(Color("tinta").opacity(0.8)).frame(width: haste * 0.7, height: 2)
                        }
                        Rectangle().fill(Color("tinta").opacity(0.6)).frame(width: 1, height: largura * 0.35)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.leading, 3)
                        Estrela().fill(Color("dourado"))
                            .overlay(Estrela().stroke(Color("tinta"), lineWidth: 1))
                            .frame(width: 16, height: 16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.leading, -5)
                    }
                    .frame(width: haste * 0.7 + 7)
                }
                .frame(width: tamanho.width, height: tamanho.height, alignment: .top)
            }
        }
        .scaleEffect(x: lado < 0 ? 1 : -1, y: 1)
        .accessibilityHidden(true)
    }
}

#Preview("EnfeiteView", traits: .sizeThatFitsLayout) {
    HStack(alignment: .top, spacing: 40) {
        ForEach(TipoEnfeite.allCases, id: \.self) { tipo in
            VStack(spacing: 20) {
                EnfeiteView(tipo: tipo, lado: -1, largura: 60)
                EnfeiteView(tipo: tipo, lado: 1, largura: 60)
                Text(tipo.nome).adaFont(.caption)
            }
        }
    }
    .padding(30)
    .background(Color("papel"))
}

#Preview("Desenho em SwiftUI · Penduricalho", traits: .sizeThatFitsLayout) {
    EnfeiteView(tipo: .penduricalho, lado: -1, largura: 110)
        .padding(28)
        .background(Color("papel"))
}
