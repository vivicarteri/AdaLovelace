import SwiftUI

struct OpcoesDeSomView: View {
    @AppStorage(Chaves.somObjetos) private var somObjetos = true
    @AppStorage(Chaves.somFosforoEChama) private var somFosforoEChama = true

    var body: some View {
        Section {
            Toggle("Sons dos alfinetes e penduricalhos caindo", isOn: $somObjetos)
                .accessibilityInputLabels(["Sons dos objetos", "Sons"])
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
    }
}
