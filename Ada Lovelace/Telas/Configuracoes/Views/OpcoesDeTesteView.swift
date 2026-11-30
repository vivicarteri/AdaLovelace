import SwiftUI

struct OpcoesDeTesteView: View {
    @AppStorage(Chaves.resetarDicas) private var resetarDicas = false
    @AppStorage(Chaves.iluminacaoDramatica) private var iluminacaoDramatica = true
    #if DEBUG
    @AppStorage(Chaves.acelerarTempo) private var acelerarTempo = false
    @AppStorage(Chaves.velocidadeDoTempo) private var velocidadeDoTempo = 2.0
    @AppStorage(Chaves.acelerarCenario) private var acelerarCenario = false
    @AppStorage(Chaves.velocidadeDoCenario) private var velocidadeDoCenario = 2.0
    #endif

    var body: some View {
        Section {
            Button(resetarDicas ? "As dicas voltam quando o app abrir de novo" : "Mostrar as dicas de novo") {
                ConfiguracoesViewModel.pedirReinicioDasDicas()
            }
            .disabled(resetarDicas)
            Toggle("Iluminação dramática", isOn: $iluminacaoDramatica)
            #if DEBUG
            Toggle("Acelerar a vela", isOn: $acelerarTempo)
            if acelerarTempo {
                ControleDeVelocidadeView(titulo: "Velocidade da vela", valor: $velocidadeDoTempo)
            }
            Toggle("Acelerar o cenário", isOn: $acelerarCenario)
            if acelerarCenario {
                ControleDeVelocidadeView(titulo: "Velocidade do cenário", valor: $velocidadeDoCenario)
            }
            #endif
        } header: {
            Text("Para testar")
        }
        #if DEBUG
        .onChange(of: acelerarCenario) { ConfiguracoesViewModel.atualizarVelocidadeDoCenario() }
        .onChange(of: velocidadeDoCenario) { ConfiguracoesViewModel.atualizarVelocidadeDoCenario() }
        #endif
    }
}
