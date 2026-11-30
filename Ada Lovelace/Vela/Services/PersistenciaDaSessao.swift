import Foundation

enum PersistenciaDaSessao {
    static func salvar(_ registro: RegistroDaSessao) {
        if let dados = try? JSONEncoder().encode(registro) {
            UserDefaults.standard.set(dados, forKey: Chaves.sessaoSalva)
        }
    }

    static func carregar() -> RegistroDaSessao? {
        guard let dados = UserDefaults.standard.data(forKey: Chaves.sessaoSalva) else { return nil }
        return try? JSONDecoder().decode(RegistroDaSessao.self, from: dados)
    }
}
