import Foundation

enum DescricaoDaDuracao {
    struct Faixa {
        let nome: String
        let tamanho: String
        let minutos: ClosedRange<Int>
        var passos: Int { (minutos.upperBound - minutos.lowerBound) / passoDoVoiceOver + 1 }
    }

    static let passoDoVoiceOver = 5

    static let faixas: [Faixa] = [
        Faixa(nome: "Duração mínima", tamanho: "tamanho mínimo",
              minutos: Int(VelaConfig.minimoMinutos)...Int(VelaConfig.minimoMinutos)),
        Faixa(nome: "Duração curta", tamanho: "tamanho pequeno", minutos: 15...30),
        Faixa(nome: "Duração curta a média", tamanho: "tamanho pequeno a médio", minutos: 35...60),
        Faixa(nome: "Duração média", tamanho: "tamanho médio", minutos: 65...120),
        Faixa(nome: "Duração longa", tamanho: "tamanho grande", minutos: 125...150),
        Faixa(nome: "Duração extra longa", tamanho: "tamanho extra grande",
              minutos: 155...Int(VelaConfig.maximoMinutos))
    ]

    static func faixa(minutos: Int) -> Faixa {
        faixas.first { minutos <= $0.minutos.upperBound } ?? faixas[faixas.count - 1]
    }

    static func texto(minutos: Int) -> String {
        faixa(minutos: minutos).nome
    }

    static func valorAcessivel(minutos: Int) -> String {
        let f = faixa(minutos: minutos)
        guard f.passos > 1 else { return f.nome }
        let posicao = (min(max(minutos, f.minutos.lowerBound), f.minutos.upperBound) - f.minutos.lowerBound) / passoDoVoiceOver + 1
        return "\(posicao) de \(f.passos), \(f.nome)"
    }

    static func posicao(paraMinutos minutos: Int) -> Double {
        let m = min(max(Double(minutos), VelaConfig.minimoMinutos), VelaConfig.maximoMinutos)
        return log(m / VelaConfig.minimoMinutos) / log(VelaConfig.maximoMinutos / VelaConfig.minimoMinutos)
    }
}
