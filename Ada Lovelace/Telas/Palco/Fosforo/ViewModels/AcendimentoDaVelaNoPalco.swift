import SwiftUI

struct AcendimentoDaVelaNoPalco {
    let fosforo: FosforoViewModel
    let sessao: SessaoVela
    let reduzirMovimento: Bool
    let bloqueado: Bool

    func acender(_ layout: LayoutPalco, peloToque: Bool = false) {
        guard !bloqueado, sessao.estado == .nova || sessao.estado == .apagada else { return }
        fosforo.acenderSozinho(layout, reduzirMovimento: reduzirMovimento, peloToque: peloToque,
                              haptics: sessao.haptics, pontaDoPavio: { [sessao] in
            layout.pontaDoPavio(posicao: sessao.config.posicaoSlider, progresso: sessao.progresso)
        }, acenderVela: sessao.acender)
    }

    func arrastar(_ valor: DragGesture.Value, layout: LayoutPalco) {
        let pavio = layout.pontaDoPavio(posicao: sessao.config.posicaoSlider, progresso: sessao.progresso)
        fosforo.arrastar(origemDoToque: valor.startLocation, deslocamento: valor.translation,
                         layout: layout, pavio: pavio, reduzirMovimento: reduzirMovimento,
                         haptics: sessao.haptics, acenderVela: sessao.acender)
    }

    func soltar(_ valor: DragGesture.Value, layout: LayoutPalco) {
        fosforo.soltar(deslocamento: valor.translation, layout: layout, haptics: sessao.haptics) {
            acender(layout, peloToque: true)
        }
    }
}
