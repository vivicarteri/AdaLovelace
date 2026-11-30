enum DescricaoDoCenario {
    static func texto(mostrarPersonagens: Bool, progresso: Double) -> String {
        let lugar = "Caixa de Teatro de Sombra da Floresta"
        guard mostrarPersonagens else { return "\(lugar). Apagada, o palco está no escuro" }
        switch progresso {
        case ..<0.5: return "\(lugar). Acesa, a cena de papel está iluminada"
        case ..<0.85: return "\(lugar). Acesa, a cena vai escurecendo aos poucos"
        default: return "\(lugar). Acesa, a noite chegou na cena"
        }
    }
}
