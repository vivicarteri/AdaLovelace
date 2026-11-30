import SwiftUI

struct FosforoView: View {
    var aceso: Bool
    var tamanho: CGFloat = MedidasDoFosforo.tamanho

    var body: some View {
        ZStack(alignment: .top) {
            if arteExiste("fosforo") {
                let altura = tamanho * 0.95
                Image("fosforo")
                    .resizable()
                    .frame(width: altura * MedidasDoFosforo.arte.width / MedidasDoFosforo.arte.height, height: altura)
            } else {
                Capsule()
                    .fill(Color("madeiraDoFosforo"))
                    .overlay(Capsule().stroke(Color("tinta"), lineWidth: 1))
                    .frame(width: tamanho * 0.08, height: tamanho * 0.8)
                    .offset(y: tamanho * 0.15)
                Ellipse()
                    .fill(Color("cortina"))
                    .overlay(Ellipse().stroke(Color("tinta"), lineWidth: 1))
                    .frame(width: tamanho * 0.14, height: tamanho * 0.2)
            }
            if aceso {
                ChamaView(tamanho: tamanho * 0.4)
                    .offset(y: -tamanho * 0.28)
            }
        }
        .frame(width: tamanho * 0.4, height: tamanho)
    }
}

#Preview("FosforoView", traits: .sizeThatFitsLayout) {
    HStack(alignment: .bottom, spacing: 40) {
        FosforoView(aceso: false)
        FosforoView(aceso: true)
        FosforoView(aceso: true, tamanho: 120)
    }
    .padding(40)
    .background(Color("fundoEscuro"))
}
