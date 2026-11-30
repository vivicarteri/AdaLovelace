#if os(iOS)
import CoreHaptics
import Foundation
import OSLog

enum PadroesHapticos {
    private static let log = Logger(subsystem: Bundle.main.bundleIdentifier ?? "AdaLovelace", category: "Haptics")

    private static let reforcoDaVibracao: [String: Double] = ["Acender": 1.8, "Apagar": 1.25]

    static func padrao(_ nome: String) -> CHHapticPattern? {
        guard let dicionario = dicionarioDoPadrao(nome) else { return nil }
        return criarPadrao(dicionario, nome: nome)
    }

    static func dicionarioDoPadrao(_ nome: String, aPartirDe inicio: TimeInterval = 0) -> [String: Any]? {
        guard let url = Bundle.main.url(forResource: nome, withExtension: "ahap") else {
            log.warning("Arquivo \(nome, privacy: .public).ahap não encontrado no bundle.")
            return nil
        }
        do {
            let dados = try Data(contentsOf: url)
            let json = try JSONSerialization.jsonObject(with: dados)
            guard var dicionario = json as? [String: Any] else { return nil }
            if var partes = dicionario["Pattern"] as? [[String: Any]] {
                if let reforco = Self.reforcoDaVibracao[nome] {
                    partes = partes.map { Self.reforcar($0, por: reforco) }
                }
                if inicio > 0 {
                    partes = partes.compactMap { Self.adiantar($0, em: inicio) }
                }
                dicionario["Pattern"] = partes
            }
            return dicionario
        } catch {
            log.error("Erro ao ler \(nome, privacy: .public).ahap: \(error.localizedDescription)")
            return nil
        }
    }

    static func criarPadrao(_ dicionario: [String: Any], nome: String) -> CHHapticPattern? {
        let comChaves = Dictionary(uniqueKeysWithValues: dicionario.map { (CHHapticPattern.Key(rawValue: $0.key), $0.value) })
        do {
            return try CHHapticPattern(dictionary: comChaves)
        } catch {
            log.error("Erro ao montar \(nome, privacy: .public).ahap: \(error.localizedDescription)")
            return nil
        }
    }

    private static func adiantar(_ parte: [String: Any], em inicio: TimeInterval) -> [String: Any]? {
        guard let chave = parte.keys.first, var item = parte[chave] as? [String: Any],
              let tempo = (item["Time"] as? NSNumber)?.doubleValue else { return parte }
        guard tempo >= inicio - 0.0001 else { return nil }
        item["Time"] = max(0, tempo - inicio)
        var nova = parte
        nova[chave] = item
        return nova
    }

    private static func reforcar(_ parte: [String: Any], por reforco: Double) -> [String: Any] {
        guard var evento = parte["Event"] as? [String: Any],
              let tipo = evento["EventType"] as? String, tipo.hasPrefix("Haptic"),
              let parametros = evento["EventParameters"] as? [[String: Any]] else { return parte }
        evento["EventParameters"] = parametros.map { parametro -> [String: Any] in
            guard parametro["ParameterID"] as? String == "HapticIntensity",
                  let valor = (parametro["ParameterValue"] as? NSNumber)?.doubleValue else { return parametro }
            var novo = parametro
            novo["ParameterValue"] = min(1, valor * reforco)
            return novo
        }
        var nova = parte
        nova["Event"] = evento
        return nova
    }
}
#endif
