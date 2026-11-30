import SwiftUI
import TipKit

@MainActor
@Observable
final class PalcoViewModel {
    let sessao: SessaoVela
    var reduzirMovimento = false
    var voiceOverLigado = false

    init(sessao: SessaoVela) {
        self.sessao = sessao
    }

    var confirmarDerreter = false

    var personalizando = false
    var cortinaFechada = false
    var trocando = false
    var afundando = false
    var velaNovaVisivel = true

    static let duracaoDoTocoSumindo: Double = 0.6
    var fumacaDaTroca: Date?
    var fumacaDoFim: Date?

    var trocandoCena = false
    var camera: CGFloat = 0
    var aberturaCaixa: CGFloat = 0
    var cameraAtiva = false
    var mostrarMiniatura = false
    var cortinaTela = false
    var mostrarBotoes = true
    var dicas = TipGroup(.firstAvailable) {
        DicaRiscarOFosforo()
        DicaSairDaCaixa()
        DicaEntrarNaCaixa()
        DicaOutroJeitoDeApagar()
    }

    var controleFosforo = FosforoViewModel()

    var acendimentoDaVela: AcendimentoDaVelaNoPalco {
        AcendimentoDaVelaNoPalco(fosforo: controleFosforo, sessao: sessao,
                                 reduzirMovimento: reduzirMovimento, bloqueado: trocando || trocandoCena)
    }

    func fecharAtelie() {
        trocarComCortina { self.personalizando = false }
    }

    func confirmarAtelie(_ config: VelaConfig) {
        trocarComCortina {
            self.sessao.config = config
            self.personalizando = false
        }
    }

    func definirVoiceOver(_ ligado: Bool) {
        voiceOverLigado = ligado
        DicaSairDaCaixa.voiceOverLigado = ligado
        DicaEntrarNaCaixa.voiceOverLigado = ligado
        DicaRiscarOFosforo.voiceOverLigado = ligado
    }

    func atualizarDicas() {
        DicaSairDaCaixa.podeSair = podeSairDaCaixa
        DicaEntrarNaCaixa.estaForaDaCaixa = sessao.foraDaCaixa
        DicaOutroJeitoDeApagar.velaAcesa = podeApagarNaCaixa
        DicaRiscarOFosforo.caixaAberta = controleFosforo.foraDaGaveta
    }

    func recolherFosforo() {
        controleFosforo.guardar(haptics: sessao.haptics)
    }

    func acaoPrincipalDaVela(_ g: LayoutPalco) {
        guard !trocando else { return }
        switch sessao.estado {
        case .acesa: apagarTocandoNaChama()
        case .nova, .apagada: acendimentoDaVela.acender(g)
        case .acabou: break
        }
    }

    func ajustarDerretimento(_ segurando: Bool) {
        if segurando { sessao.comecarADerreter() } else { sessao.pararDeDerreter() }
    }

    func pedirConfirmacaoParaDerreter() {
        confirmarDerreter = true
    }

    func derreterAteOFim() {
        sessao.derreterAteOFim()
    }
}
