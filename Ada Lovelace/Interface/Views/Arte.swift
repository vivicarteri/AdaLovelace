import SwiftUI

struct Arte<Provisorio: View>: View {
    let nome: String
    let provisorio: () -> Provisorio

    init(_ nome: String, @ViewBuilder provisorio: @escaping () -> Provisorio) {
        self.nome = nome
        self.provisorio = provisorio
    }

    var body: some View {
        if arteExiste(nome) {
            Image(nome).resizable().scaledToFit()
        } else {
            provisorio()
        }
    }
}

#Preview("Cores", traits: .sizeThatFitsLayout) {
    let cores: [(nome: String, cor: Color)] = [
        ("papel", Color("papel")), ("tinta", Color("tinta")),
        ("fundoEscuro", Color("fundoEscuro")), ("fundoClaro", Color("fundoClaro")),
        ("cortina", Color("cortina")), ("dourado", Color("dourado")),
        ("cera", Color("cera")), ("madeira", Color("madeira")),
    ]
    LazyVGrid(columns: Array(repeating: GridItem(.fixed(90)), count: 4), spacing: 16) {
        ForEach(cores, id: \.nome) { item in
            VStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 10)
                    .fill(item.cor)
                    .frame(height: 60)
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(.gray, lineWidth: 1))
                Text(item.nome).adaFont(.caption)
            }
        }
    }
    .padding()
}

#Preview("Arte: com e sem imagem", traits: .sizeThatFitsLayout) {
    HStack(spacing: 24) {
        VStack {
            Arte("cenarioLua") { Circle().fill(Color("cortina")) }
                .frame(width: 120, height: 120)
            Text("\"cenarioLua\" está no Assets")
        }
        VStack {
            Arte("naoExiste") { Circle().fill(Color("cortina")) }
                .frame(width: 120, height: 120)
            Text("sem imagem → provisório")
        }
    }
    .adaFont(.caption)
    .foregroundStyle(Color("papel"))
    .padding()
    .background(Color("fundoEscuro"))
}
