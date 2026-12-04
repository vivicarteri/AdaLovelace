import SwiftUI
import TipKit

struct BarraDoPalcoView: View {
    let modelo: PalcoViewModel
    @EnvironmentObject private var sessao: SessaoVela
    let abrirConfiguracoes: () -> Void

    var body: some View {
        let dica = modelo.dicaAtual is DicaRiscarOFosforo ? nil : modelo.dicaAtual
        let mostraSeta = dica is DicaSairDaCaixa || dica is DicaEntrarNaCaixa

        return VStack {
            HStack {
                if sessao.foraDaCaixa {
                    BotaoRedondo(icone: "arrow.up.left.and.arrow.down.right", rotulo: "Aproximar a caixa",
                                 tamanho: MedidasBarraDoPalco.diametro,
                                 comandosDeVoz: ["Entrar na caixa", "Voltar para a vela", "Aproximar"],
                                 dica: "Volta para a vela dentro da caixa", acao: modelo.entrarNaCaixa)
                } else if modelo.podeSairDaCaixa {
                    BotaoRedondo(icone: "arrow.down.right.and.arrow.up.left", rotulo: "Afastar a caixa",
                                 tamanho: MedidasBarraDoPalco.diametro,
                                 comandosDeVoz: ["Teatro de sombras", "Afastar", "Sair da caixa"],
                                 dica: "Mostra as sombras da vela na parede", acao: modelo.sairDaCaixa)
                        .transition(.opacity)
                }
                Spacer()
                BotaoRedondo(icone: "gearshape", rotulo: "Configurações", tamanho: MedidasBarraDoPalco.diametro,
                             comandosDeVoz: ["Abrir configurações", "Ajustes"], acao: abrirConfiguracoes)
            }
            .animation(.spring(duration: 0.6), value: modelo.podeSairDaCaixa)

            if let dica {
                TipView(dica)
                    .frame(maxWidth: 340)
                    .frame(maxWidth: .infinity, alignment: mostraSeta ? .leading : .center)
            }
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, MedidasBarraDoPalco.margemSuperior)
    }
}
