import SwiftUI

struct CamadaDescrita: Identifiable {
    let id: String
    let titulo: String
    let descricao: String
    let faixa: ClosedRange<CGFloat>
    var aoVivo: ParteDaCena? = nil
}

@MainActor
enum DescricaoDaCena {
    static func camadas(sombra: Bool) -> [CamadaDescrita] {
        let ceu: ClosedRange<CGFloat> = sombra ? 0.16...0.40 : 0.10...0.38
        let elementosDoCeu: [CamadaDescrita] = [
            CamadaDescrita(id: "estrelas", titulo: "Céu: estrelas",
                           descricao: sombra ? "Estrelas. Sombras nítidas de estrelas que balançam devagar no alto da parede."
                                             : "Estrelas. Estrelas de papel que balançam devagar.",
                           faixa: ceu, aoVivo: .estrelas),
            CamadaDescrita(id: "solELua", titulo: "Céu: sol e lua",
                           descricao: sombra ? "Sol e lua. As sombras do sol, com as hélices girando atrás do rosto, e sombras lua."
                                             : "Sol e lua. O sol tem hélices que giram atrás do rosto,o sol e a lua tem olhos que piscam suavemente.",
                           faixa: ceu, aoVivo: .solELua),
            CamadaDescrita(id: "nuvens", titulo: "Céu: nuvens",
                           descricao: sombra ? "Nuvens. Sombras de nuvens bem lentas."
                                             : "Nuvens. Nuvens brancas de papel, bem lentas.",
                           faixa: ceu, aoVivo: .nuvens),
            CamadaDescrita(id: "passarinhos", titulo: "Céu: passarinhos",
                           descricao: sombra ? "Passarinhos. Sombras de passarinhos."
                                             : "Passarinhos. Passarinhos de papel com olhos que piscam suavemente.",
                           faixa: ceu, aoVivo: .passarinhos),
            CamadaDescrita(id: "coracao", titulo: "Céu: coração",
                           descricao: sombra ? "Coração. A sombra de um coração com fitas, que aparece uma vez depois do eclipse."
                                             : "Coração. Um coração de papel com fitas, que aparece uma vez depois do eclipse.",
                           faixa: ceu, aoVivo: .coracao)
        ]
        if sombra {
            return elementosDoCeu + [
                CamadaDescrita(id: "arvoresDeTras", titulo: "Floresta: árvores do fundo",
                               descricao: "Árvores do fundo. Uma fileira de árvores altas e finas, longe da chama. A sombra delas é clara.",
                               faixa: 0.40...0.52),
                CamadaDescrita(id: "arvoresDaFrente", titulo: "Floresta: árvores da frente",
                               descricao: "Árvores da frente. Troncos maiores, recortados em papel, mais perto da chama. A sombra fica maior, mais escura e borrada.",
                               faixa: 0.52...0.62),
                CamadaDescrita(id: "arbustos", titulo: "Floresta: arbustos",
                               descricao: "Arbustos. Moitas arredondadas junto ao chão, coladas na chama. Viram uma massa escura e desfocada na base da parede.",
                               faixa: 0.62...0.70),
                CamadaDescrita(id: "coelho", titulo: "Floresta: coelho",
                               descricao: "Coelho. A sombra nítida de um coelho sentado, virando a cabeça. De vez em quando ele pula para outro lugar.",
                               faixa: 0.58...0.68, aoVivo: .coelho)
            ]
        }
        return elementosDoCeu + [
            CamadaDescrita(id: "arvoresDeTras", titulo: "Floresta: árvores do fundo",
                           descricao: "Árvores do fundo. Uma fileira de árvores marrom-escuro, finas e altas, quase sumindo na noite.",
                           faixa: 0.38...0.50),
            CamadaDescrita(id: "arvoresDaFrente", titulo: "Floresta: árvores da frente",
                           descricao: "Árvores da frente. Troncos marrom-claro, recortados em papel, com contorno marcado, na frente da fileira marrom-escuro.",
                           faixa: 0.50...0.60),
            CamadaDescrita(id: "arbustos", titulo: "Floresta: arbustos",
                           descricao: "Arbustos. Moitas arredondadas em tons de verde, na beira do palco, em volta da vela.",
                           faixa: 0.60...0.68),
            CamadaDescrita(id: "coelho", titulo: "Floresta: coelho",
                           descricao: "Coelho. Um coelho de papel sentado na frente dos arbustos, virando a cabeça. De vez em quando ele pula para outro lugar.",
                           faixa: 0.56...0.68, aoVivo: .coelho)
        ]
    }
}
