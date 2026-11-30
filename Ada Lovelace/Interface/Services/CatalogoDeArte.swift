import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

@MainActor private enum CacheDeArte {
    static var valores: [String: Bool] = [:]
}

@MainActor
func arteExiste(_ nome: String) -> Bool {
    if let existe = CacheDeArte.valores[nome] { return existe }

    let existe: Bool
    #if canImport(UIKit)
    existe = UIImage(named: nome) != nil
    #elseif canImport(AppKit)
    existe = NSImage(named: nome) != nil
    #else
    existe = false
    #endif

    CacheDeArte.valores[nome] = existe
    return existe
}
