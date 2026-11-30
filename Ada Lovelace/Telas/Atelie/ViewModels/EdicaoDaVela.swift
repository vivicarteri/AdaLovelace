import SwiftUI
import Foundation

extension AtelieViewModel {
    func mudarTamanho(_ nova: Double) {
        let antes = rascunho.minutos
        rascunho.posicaoSlider = max(0, min(1, nova))
        if rascunho.minutos != antes { haptics.tique() }

    }

    func mudarDuracao(_ minutos: Int) {
        let limitado = min(max(minutos, Int(VelaConfig.minimoMinutos)), Int(VelaConfig.maximoMinutos))
        mudarTamanho(DescricaoDaDuracao.posicao(paraMinutos: limitado))
    }

    func colocarPeloVoiceOver(_ tipo: TipoEnfeite, _ lugar: LugarNaVela, _ g: LayoutAtelie, estilo pedido: Int? = nil) {
        guard rascunho.sobram(tipo) > 0 else {
            anunciar("Não sobrou nenhum \(tipo.nome) na caixinha")
            return
        }
        if let pedido, tipo == .alfinete, sobram(estilo: pedido) == 0 {
            anunciar("Não sobrou nenhum alfinete de \(DescricaoDoEnfeite.desenho(pedido)) na almofada")
            return
        }
        let alturaCheia = g.alturaCheia(rascunho.posicaoSlider)
        let tamanho = TamanhoEnfeite.daVela(largura: g.larguraVela, alturaCheia: alturaCheia)

        let naEsquerda = rascunho.enfeites.filter { $0.lado < 0 }.count
        let naDireita = rascunho.enfeites.count - naEsquerda
        let lados: [Double] = naEsquerda <= naDireita ? [-1, 1] : [1, -1]

        var escolhido: (altura: Double, lado: Double)? = nil
        for lado in lados {
            guard let altura = rascunho.acomodar(tipo, altura: lugar.altura, lado: lado, tamanho: tamanho) else { continue }
            let distancia = abs(altura - lugar.altura)
            if let atual = escolhido, abs(atual.altura - lugar.altura) <= distancia + 0.0001 { continue }
            escolhido = (altura, lado)
        }

        guard let escolhido else {
            anunciar("Não cabe mais nenhum \(tipo.nome) na vela")
            return
        }
        var estilo = rascunho.quantos(tipo) % Enfeite.quantosEstilos
        if tipo == .alfinete, let vaga = ArteAtelie.vagas.indices.first(where: {
            !vagasUsadas.contains($0) && (pedido == nil || ArteAtelie.vagas[$0].estilo == pedido)
        }) {
            vagasUsadas.insert(vaga)
            estilo = ArteAtelie.vagas[vaga].estilo
        }
        rascunho.enfeites.append(Enfeite(tipo: tipo, altura: escolhido.altura, lado: escolhido.lado, estilo: estilo))
        haptics.tique()
        let nome = DescricaoDoEnfeite.nome(tipo, estilo: estilo)
        let onde = "\(DescricaoDoEnfeite.altura(escolhido.altura)), \(DescricaoDoEnfeite.lado(escolhido.lado))"
        if abs(escolhido.altura - lugar.altura) > 0.03 {
            anunciar("Objeto reorganizado para evitar sobreposição. \(nome) \(onde)")
        } else {
            anunciar("\(nome) colocado \(onde)")
        }
    }

    func remover(_ enfeite: Enfeite) {
        rascunho.enfeites.removeAll { $0.id == enfeite.id }
        if enfeite.tipo == .alfinete { devolverAlfinete(enfeite.desenho) }
        rascunho.marcas.append(Marca(altura: enfeite.altura, lado: enfeite.lado))
        haptics.tique()
        anunciar("Objeto retornado à caixinha")
    }

    func rotulo(_ enfeite: Enfeite) -> String {
        "\(DescricaoDoEnfeite.nome(enfeite.tipo, estilo: enfeite.desenho)), \(DescricaoDoEnfeite.lado(enfeite.lado)), \(DescricaoDoEnfeite.altura(enfeite.altura))"
    }

    func sobram(estilo: Int) -> Int {
        ArteAtelie.vagas.indices.filter { ArteAtelie.vagas[$0].estilo == estilo && !vagasUsadas.contains($0) }.count
    }

    func rotuloDaAlmofada(_ almofada: Int) -> String {
        let partes = ArteAtelie.estilos(daAlmofada: almofada)
            .map { (quantos: sobram(estilo: $0), desenho: DescricaoDoEnfeite.desenho($0)) }
            .filter { $0.quantos > 0 }
        guard let primeira = partes.first else { return "Almofada sem alfinetes" }
        var texto = "Almofada com \(primeira.quantos) \(primeira.quantos == 1 ? "alfinete" : "alfinetes") de \(primeira.desenho)"
        for parte in partes.dropFirst() {
            texto += " e \(parte.quantos) de \(parte.desenho)"
        }
        return texto
    }

    func anunciar(_ texto: String) {
        AccessibilityNotification.Announcement(texto).post()
    }

    static func estiloDaPeca(_ tipo: TipoEnfeite, _ peca: Int?) -> Int {
        guard tipo == .alfinete, let peca, ArteAtelie.vagas.indices.contains(peca) else { return 0 }
        return ArteAtelie.vagas[peca].estilo
    }

    private func devolverAlfinete(_ estilo: Int) {
        if let vaga = vagaQueVaiVoltar(estilo) {
            vagasUsadas.remove(vaga)
        }
    }

    func vagaQueVaiVoltar(_ estilo: Int) -> Int? {
        let usadas = vagasUsadas.sorted()
        return usadas.last(where: { ArteAtelie.vagas[$0].estilo == estilo }) ?? usadas.last
    }

    static func vagasOcupadas(por config: VelaConfig) -> Set<Int> {
        var usadas = Set<Int>()
        for enfeite in config.enfeites where enfeite.tipo == .alfinete {
            let livres = ArteAtelie.vagas.indices.filter { !usadas.contains($0) }
            if let vaga = livres.first(where: { ArteAtelie.vagas[$0].estilo == enfeite.desenho }) ?? livres.first {
                usadas.insert(vaga)
            }
        }
        return usadas
    }
}
