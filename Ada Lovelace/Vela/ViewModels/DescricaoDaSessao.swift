import SwiftUI

extension SessaoVela {
    var tamanhoDaVela: String {
        DescricaoDaDuracao.faixa(minutos: config.minutos).tamanho
    }

    var descricaoDaVela: String {
        switch estado {
        case .nova: return "Vela nova, \(tamanhoDaVela), apagada" + descricaoDosEnfeites
        case .acabou: return "A vela acabou"
        default: return "Vela \(tamanhoDaVela), \(estadoDaVela.minusculaNoComeco)"
        }
    }

    var estadoDaVela: String {
        let tamanho = tamanhoDaVela.prefix(1).uppercased() + tamanhoDaVela.dropFirst()
        switch estado {
        case .nova: return "Vela nova, \(tamanhoDaVela), apagada" + descricaoDosEnfeites
        case .acesa: return "\(tamanho), acesa, \(quantoQueimou)\(ritmoDaVela)" + descricaoDosEnfeites
        case .apagada: return "\(tamanho), apagada, \(quantoQueimou)" + descricaoDosEnfeites
        case .acabou: return "A vela acabou"
        }
    }

    private var quantoQueimou: String {
        switch progresso {
        case ..<0.05: "inteira"
        case ..<0.25: "quase inteira"
        case ..<0.5: "chegando na metade"
        case ..<0.75: "passou da metade"
        case ..<1: "quase no fim"
        default: "acabou"
        }
    }

    private var ritmoDaVela: String { derretimentoAcelerado ? ", derretendo mais rápido" : "" }

    private var descricaoDosEnfeites: String {
        let presos = config.enfeites.filter { !caidos.contains($0.id) }.count
        switch (config.enfeites.isEmpty, presos) {
        case (true, _): return ""
        case (false, 0): return ". Todos os enfeites já caíram"
        case (false, 1): return ". Ainda resta um enfeite preso na cera"
        default: return ". Ainda restam \(presos) enfeites presos na cera"
        }
    }
}

private extension String {
    var minusculaNoComeco: String { prefix(1).lowercased() + dropFirst() }
}
