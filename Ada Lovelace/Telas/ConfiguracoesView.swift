//  ConfiguracoesView.swift
//  Abre de qualquer tela pela engrenagem (também com a vela acesa).
//
//  Regras de negócio (Configurações): ligar/desligar sons dos objetos, sons do fósforo e da chama,
//  apagar com sopro e sensores de movimento (Core Motion).

import SwiftUI

struct ConfiguracoesView: View {
    @AppStorage(Chaves.somObjetos) private var somObjetos = true
    @AppStorage(Chaves.somFosforoEChama) private var somFosforoEChama = true
    @AppStorage(Chaves.apagarSoprando) private var apagarSoprando = true
    @AppStorage(Chaves.movimento) private var movimento = true
    @AppStorage(Chaves.resetarDicas) private var resetarDicas = false
    @AppStorage(Chaves.iluminacaoDramatica) private var iluminacaoDramatica = true
    #if DEBUG
    @AppStorage(Chaves.acelerarTempo) private var acelerarTempo = false
    @AppStorage(Chaves.velocidadeDoTempo) private var velocidadeDoTempo = 2.0
    @AppStorage(Chaves.acelerarCenario) private var acelerarCenario = false
    @AppStorage(Chaves.velocidadeDoCenario) private var velocidadeDoCenario = 2.0
    #endif
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        #if os(macOS)
        // MAC: abre pelo menu Candle Tales → Ajustes… (⌘,), numa janela própria do Mac.
        // Não precisa do botão OK: a janela fecha como qualquer janela do Mac.
        formulario
            .formStyle(.grouped)
            .frame(width: 480)
            .fixedSize(horizontal: false, vertical: true)
            .tint(Cores.cortina)
        #else
        NavigationStack {
            formulario
            .navigationTitle("Configurações")
            .toolbarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Configurações").adaFont(.sectionTitle)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("OK") { dismiss() }
                }
            }
        }
        .tint(Cores.cortina)
        #endif
    }

    private var formulario: some View {
            Form {
                Section {
                    // Os nomes dizem exatamente o que muda na experiência
                    Toggle("Sons dos alfinetes e penduricalhos caindo", isOn: $somObjetos)
                        .accessibilityInputLabels(["Sons dos objetos", "Sons"])
                    // Riscar, acender, apagar e o pavio queimando ao fundo
                    Toggle("Sons do fósforo e da vela", isOn: $somFosforoEChama)
                        .accessibilityInputLabels(["Sons do fósforo e da vela", "Sons do fósforo", "Sons da vela", "Sons da chama"])
                } header: {
                    Text("Som")
                } footer: {
                    #if os(iOS)
                    Text("Desligar os sons não desliga as vibrações.")
                        .adaFont(.footnote)
                    #endif
                }

                Section {
                    Toggle("Apagar a vela com um sopro (usa o microfone)", isOn: $apagarSoprando)
                        .accessibilityInputLabels(["Apagar soprando", "Sopro", "Microfone"])
                    #if os(iOS)
                    // O Mac não tem sensor de movimento
                    Toggle("Inclinar e virar o aparelho mexem na vela (sensores de movimento)", isOn: $movimento)
                        .accessibilityInputLabels(["Usar o movimento do aparelho", "Movimento", "Sensores"])
                    #endif
                } header: {
                    Text("Jeitos de apagar")
                } footer: {
                    #if os(macOS)
                    Text("Sopre na direção do microfone do Mac com a vela acesa (se precisar, permita o microfone em Ajustes do Sistema › Privacidade e Segurança › Microfone). Clicar na chama sempre apaga. Com o VoiceOver, as ações da vela também apagam a chama e aceleram o derretimento.")
                        .adaFont(.footnote)
                    #else
                    Text("Sopre na direção da chama com a vela acesa (se precisar, permita o microfone nos Ajustes do aparelho). Com o movimento ligado, inclinar faz a vela derreter mais rápido e virar de cabeça para baixo apaga. Tocar na chama sempre apaga. Com o VoiceOver, as ações da vela também apagam a chama e aceleram o derretimento.")
                        .adaFont(.footnote)
                    #endif
                }

                Section {
                    Button(resetarDicas ? "As dicas voltam quando o app abrir de novo" : "Mostrar as dicas de novo") {
                        resetarDicas = true
                    }
                    .disabled(resetarDicas)
                    Toggle("Iluminação dramática", isOn: $iluminacaoDramatica)
                    #if DEBUG
                    Toggle("Acelerar a vela", isOn: $acelerarTempo)
                    if acelerarTempo {
                        controleDeVelocidade("Velocidade da vela", valor: $velocidadeDoTempo)
                    }
                    Toggle("Acelerar o cenário", isOn: $acelerarCenario)
                    if acelerarCenario {
                        controleDeVelocidade("Velocidade do cenário", valor: $velocidadeDoCenario)
                    }
                    #endif
                } header: {
                    Text("Para testar")
                } footer: {
                    Text("As dicas voltam a aparecer depois de fechar e abrir o app.")
                }
            }
            #if DEBUG
            .onChange(of: acelerarCenario) { RelogioDaHistoria.atualizarVelocidadeDeTeste() }
            .onChange(of: velocidadeDoCenario) { RelogioDaHistoria.atualizarVelocidadeDeTeste() }
            #endif
    }

    #if DEBUG
    private func controleDeVelocidade(_ titulo: LocalizedStringKey, valor: Binding<Double>) -> some View {
        let multiplicador = Int(valor.wrappedValue)
        return VStack(alignment: .leading) {
            Text("\(Text(titulo)) (\(multiplicador)×)")
            Slider(value: valor, in: 2...100, step: 1) {
                Text(titulo)
            } minimumValueLabel: {
                Text("2×")
            } maximumValueLabel: {
                Text("100×")
            }
            .accessibilityValue("\(multiplicador) vezes mais rápido")
        }
    }
    #endif
}

#Preview {
    ConfiguracoesView()
}
