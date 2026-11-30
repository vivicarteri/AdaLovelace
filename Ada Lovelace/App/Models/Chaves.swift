import Foundation

enum Chaves {
    static let apagarSoprando = "apagarSoprando"
    static let acelerarTempo = "acelerarTempo"
    static let velocidadeDoTempo = "velocidadeDoTempo"
    #if DEBUG
    static let acelerarCenario = "acelerarCenario"
    static let velocidadeDoCenario = "velocidadeDoCenario"
    #endif
    static let sessaoSalva = "sessaoSalva"
    static let somObjetos = "somObjetos"
    static let somFosforoEChama = "somFosforoEChama"
    static let movimento = "movimentoLigado"
    static let resetarDicas = "resetarDicas"
    static let iluminacaoDramatica = "iluminacaoDramatica"

    static func ligado(_ chave: String, padrao: Bool = true) -> Bool {
        UserDefaults.standard.object(forKey: chave) as? Bool ?? padrao
    }
}
