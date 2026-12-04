import SwiftUI

enum ArteAnimada {
    static let fpsPadrao: Double = 12

    private static var contagem: [String: Int] = [:]

    static func quadros(_ nome: String) -> Int {
        if let n = contagem[nome] { return n }
        var n = 0
        while arteExiste("\(nome)_\(n + 1)") { n += 1 }
        contagem[nome] = n
        return n
    }
}
