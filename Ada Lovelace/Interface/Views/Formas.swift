import SwiftUI

struct Gota: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let raio = r.width / 2
        let centro = CGPoint(x: r.midX, y: r.maxY - raio)
        p.move(to: CGPoint(x: r.midX, y: r.minY))
        p.addQuadCurve(to: CGPoint(x: r.maxX, y: centro.y),
                       control: CGPoint(x: r.maxX, y: r.minY + r.height * 0.45))
        p.addArc(center: centro, radius: raio, startAngle: .degrees(0), endAngle: .degrees(180), clockwise: false)
        p.addQuadCurve(to: CGPoint(x: r.midX, y: r.minY),
                       control: CGPoint(x: r.minX, y: r.minY + r.height * 0.45))
        p.closeSubpath()
        return p
    }
}

struct Estrela: Shape {
    var pontas = 5
    var miolo: CGFloat = 0.45

    func path(in r: CGRect) -> Path {
        var p = Path()
        let centro = CGPoint(x: r.midX, y: r.midY)
        let fora = min(r.width, r.height) / 2
        let dentro = fora * miolo
        for i in 0..<(pontas * 2) {
            let raio = i.isMultiple(of: 2) ? fora : dentro
            let angulo = Double(i) * .pi / Double(pontas) - .pi / 2
            let ponto = CGPoint(x: centro.x + raio * CGFloat(cos(angulo)),
                                y: centro.y + raio * CGFloat(sin(angulo)))
            if i == 0 { p.move(to: ponto) } else { p.addLine(to: ponto) }
        }
        p.closeSubpath()
        return p
    }
}

#Preview("Gota", traits: .sizeThatFitsLayout) {
    HStack(alignment: .bottom, spacing: 30) {
        Gota()
            .fill(Color("dourado"))
            .overlay(Gota().stroke(Color("tinta"), lineWidth: 2))
            .frame(width: 40, height: 90)
        Gota()
            .stroke(Color("tinta"), lineWidth: 2)
            .frame(width: 60, height: 90)
    }
    .padding(30)
    .background(Color("papel"))
}

#Preview("Estrela", traits: .sizeThatFitsLayout) {
    HStack(spacing: 24) {
        Estrela()
            .fill(Color("dourado"))
            .overlay(Estrela().stroke(Color("tinta"), lineWidth: 1.5))
        Estrela()
            .stroke(Color("tinta"), lineWidth: 1.5)
        Estrela(pontas: 8, miolo: 0.6)
            .fill(Color("dourado"))
            .overlay(Estrela(pontas: 8, miolo: 0.6).stroke(Color("tinta"), lineWidth: 1.5))
        Estrela(miolo: 0.25)
            .fill(Color("cortina"))
    }
    .frame(height: 60)
    .padding(30)
    .background(Color("papel"))
}
