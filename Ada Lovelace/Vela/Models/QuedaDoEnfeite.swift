import CoreGraphics

enum QuedaDoEnfeite {
    static let tempoDoAlto: Double = 0.6

    static func tempo(distancia: CGFloat, alturaMaxima: CGFloat) -> Double {
        guard alturaMaxima > 0 else { return 0 }
        return tempoDoAlto * Double(max(0, distancia) / alturaMaxima).squareRoot()
    }
}
