import SwiftUI

// MARK: - Oven shapes
/// A wood-fired oven silhouette: straight sides, domed top, flat base.
struct OvenArch: Shape {
    func path(in rect: CGRect) -> Path {
        guard rect.width > 0, rect.height > 0 else { return Path() }

        let radius = rect.width / 2
        let domeBottom = min(rect.minY + radius, rect.maxY)
        let footRadius = min(rect.width * 0.06, rect.height * 0.1)

        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY - footRadius))
        path.addLine(to: CGPoint(x: rect.minX, y: domeBottom))
        path.addArc(
            center: CGPoint(x: rect.midX, y: domeBottom),
            radius: radius,
            startAngle: .degrees(180),
            endAngle: .degrees(0),
            clockwise: false
        )
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - footRadius))
        path.addQuadCurve(to: CGPoint(x: rect.maxX - footRadius, y: rect.maxY),
                          control: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + footRadius, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY - footRadius),
                          control: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// A teardrop flame with a sharp tip.
struct FlameShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height

        var path = Path()
        path.move(to: CGPoint(x: w * 0.5, y: 0))
        path.addCurve(to: CGPoint(x: w, y: h * 0.66),
                      control1: CGPoint(x: w * 0.60, y: h * 0.20),
                      control2: CGPoint(x: w, y: h * 0.36))
        path.addQuadCurve(to: CGPoint(x: w * 0.5, y: h),
                          control: CGPoint(x: w, y: h * 0.94))
        path.addQuadCurve(to: CGPoint(x: 0, y: h * 0.66),
                          control: CGPoint(x: 0, y: h * 0.94))
        path.addCurve(to: CGPoint(x: w * 0.5, y: 0),
                      control1: CGPoint(x: 0, y: h * 0.36),
                      control2: CGPoint(x: w * 0.40, y: h * 0.20))
        path.closeSubpath()
        return path
    }
}
