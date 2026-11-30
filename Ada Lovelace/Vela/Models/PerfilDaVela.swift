import SwiftUI

enum PerfilDaVela {
    struct Linhas {
        let largura: CGFloat
        let bordas: [(esquerda: CGFloat, direita: CGFloat)?]
    }

    static let topo = ler("velaTopo")
    static let corpo = ler("velaCorpo")

    private static func ler(_ nome: String) -> Linhas? {
        #if canImport(UIKit)
        guard let imagem = UIImage(named: nome)?.cgImage else { return nil }
        let w = imagem.width, h = imagem.height
        guard w > 0, h > 0 else { return nil }
        var pixels = [UInt8](repeating: 0, count: w * h * 4)
        let desenhou = pixels.withUnsafeMutableBytes { bytes -> Bool in
            guard let contexto = CGContext(data: bytes.baseAddress, width: w, height: h,
                                           bitsPerComponent: 8, bytesPerRow: w * 4,
                                           space: CGColorSpaceCreateDeviceRGB(),
                                           bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            else { return false }
            contexto.draw(imagem, in: CGRect(x: 0, y: 0, width: w, height: h))
            return true
        }
        guard desenhou else { return nil }

        var bordas: [(esquerda: CGFloat, direita: CGFloat)?] = []
        bordas.reserveCapacity(h)
        for y in 0..<h {
            let linha = y * w * 4
            var esquerda = -1
            for x in 0..<w where pixels[linha + x * 4 + 3] > 128 { esquerda = x; break }
            guard esquerda >= 0 else { bordas.append(nil); continue }
            var direita = esquerda
            for x in stride(from: w - 1, through: esquerda, by: -1) where pixels[linha + x * 4 + 3] > 128 {
                direita = x; break
            }
            bordas.append((CGFloat(esquerda), CGFloat(direita + 1)))
        }
        return Linhas(largura: CGFloat(w), bordas: bordas)
        #else
        return nil
        #endif
    }

    static func borda(_ linhas: Linhas, fracao: CGFloat, lado: Double) -> CGFloat? {
        let n = linhas.bordas.count
        guard n > 0, fracao.isFinite else { return nil }
        let alvo = min(n - 1, max(0, Int(fracao * CGFloat(n))))
        for distancia in 0..<n {
            for y in [alvo + distancia, alvo - distancia] where y >= 0 && y < n {
                if let b = linhas.bordas[y] {
                    return (lado < 0 ? b.esquerda : b.direita) - linhas.largura / 2
                }
            }
        }
        return nil
    }
}
