import SwiftUI
import Foundation

// MARK: - Deterministic little random source (so cheese specks never flicker)

private struct SeededRNG: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed &* 6364136223846793005 &+ 1442695040888963407 }
    mutating func next() -> UInt64 {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return state
    }
}

// MARK: - Dough

struct DoughDisc: View {
    var baked: Bool = false

    var body: some View {
        GeometryReader { geo in
            let d = min(geo.size.width, geo.size.height)
            Circle()
                .fill(
                    RadialGradient(
                        stops: [
                            .init(color: Theme.dough, location: 0.00),
                            .init(color: Theme.dough, location: 0.86),
                            .init(color: baked ? Theme.crustDark : Theme.crust, location: 0.90),
                            .init(color: baked ? Theme.crustBaked : Theme.crustDark, location: 1.00)
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: d / 2
                    )
                )
        }
    }
}

// MARK: - Sauce

struct SauceLayer: View {
    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [Theme.sauce, Theme.sauceDark],
                    center: .center,
                    startRadius: 0,
                    endRadius: 90
                )
            )
    }
}

// MARK: - Cheese

struct CheeseLayer: View {
    var toasted: Bool = false

    var body: some View {
        Circle()
            .fill(fill)
            .overlay(specks)
            .clipShape(Circle())
    }

    private var fill: AnyShapeStyle {
        if toasted {
            return AnyShapeStyle(
                LinearGradient(
                    colors: [Theme.cheese, Theme.cheeseBake, Theme.cheese],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
        return AnyShapeStyle(Theme.cheese)
    }

    private var specks: some View {
        Canvas { context, size in
            var rng = SeededRNG(seed: 20240614)
            let w = Double(size.width)
            let h = Double(size.height)
            let alpha = toasted ? 0.26 : 0.42

            for _ in 0..<26 {
                let x = Double.random(in: 0...w, using: &rng)
                let y = Double.random(in: 0...h, using: &rng)
                let r = Double.random(in: (w * 0.014)...(w * 0.032), using: &rng)
                context.fill(
                    Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)),
                    with: .color(Color.white.opacity(alpha))
                )
            }

            if toasted {
                // a few browned blisters
                for _ in 0..<7 {
                    let x = Double.random(in: 0...w, using: &rng)
                    let y = Double.random(in: 0...h, using: &rng)
                    let r = Double.random(in: (w * 0.03)...(w * 0.07), using: &rng)
                    context.fill(
                        Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)),
                        with: .color(Theme.crust.opacity(0.42))
                    )
                }
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Pepperoni (hand drawn, no emoji for this one)

struct PepperoniChip: View {
    var body: some View {
        GeometryReader { geo in
            let d = min(geo.size.width, geo.size.height)
            Circle()
                .fill(
                    RadialGradient(
                        stops: [
                            .init(color: Color(red: 0.757, green: 0.263, blue: 0.169), location: 0.0),
                            .init(color: Color(red: 0.478, green: 0.129, blue: 0.086), location: 0.7),
                            .init(color: Color(red: 0.357, green: 0.094, blue: 0.059), location: 1.0)
                        ],
                        center: UnitPoint(x: 0.35, y: 0.30),
                        startRadius: 0,
                        endRadius: d * 0.75
                    )
                )
                .overlay(
                    Canvas { context, size in
                        var rng = SeededRNG(seed: 991)
                        let w = Double(size.width)
                        let h = Double(size.height)
                        let r = w * 0.075
                        for _ in 0..<5 {
                            let x = Double.random(in: (w * 0.2)...(w * 0.8), using: &rng)
                            let y = Double.random(in: (h * 0.2)...(h * 0.8), using: &rng)
                            context.fill(
                                Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)),
                                with: .color(Color.black.opacity(0.22))
                            )
                        }
                    }
                    .clipShape(Circle())
                )
                .overlay(
                    Circle().strokeBorder(Color.black.opacity(0.25), lineWidth: max(1, d * 0.08))
                )
        }
    }
}

// MARK: - A single topping mark

struct ToppingMark: View {
    let ingredient: Ingredient
    let size: CGFloat

    var body: some View {
        Group {
            if let emoji = ingredient.emoji {
                Text(emoji)
                    .font(.system(size: size))
            } else {
                PepperoniChip()
                    .frame(width: size * 0.9, height: size * 0.9)
            }
        }
        .shadow(color: .black.opacity(0.25), radius: 1.5, x: 0, y: 2)
    }
}

/// Wraps a topping so it pops into place when it first appears.
private struct PoppingTopping: View {
    let topping: PlacedTopping
    let size: CGFloat
    @State private var shown = false

    var body: some View {
        ToppingMark(ingredient: topping.ingredient, size: size)
            .rotationEffect(.degrees(topping.rotation))
            .scaleEffect(shown ? 1 : 0.1)
            .onAppear {
                withAnimation(.spring(response: 0.28, dampingFraction: 0.5)) { shown = true }
            }
    }
}

// MARK: - Slice lines

struct SliceLine: Shape {
    var angle: Double

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        // Stops short of the crust so the cuts stay on the cheese.
        let radius = Double(min(rect.width, rect.height)) / 2 * 0.82
        let a = angle * Double.pi / 180
        let dx = CGFloat(cos(a) * radius)
        let dy = CGFloat(sin(a) * radius)
        var path = Path()
        path.move(to: CGPoint(x: center.x - dx, y: center.y - dy))
        path.addLine(to: CGPoint(x: center.x + dx, y: center.y + dy))
        return path
    }
}

// MARK: - The pizza itself

struct PizzaView: View {
    var hasSauce: Bool = false
    var hasCheese: Bool = false
    var toppings: [PlacedTopping] = []
    var baked: Bool = false
    var sliced: Bool = false
    /// Toppings pop in as they land (prep screen) instead of appearing at once.
    var animateToppings: Bool = false

    var body: some View {
        GeometryReader { geo in
            let d = min(geo.size.width, geo.size.height)
            // Leaves a bare dough rim between the sauce and the crust.
            let inset = d * 0.135
            let toppingSize = d * 0.135

            ZStack {
                DoughDisc(baked: baked)

                if hasSauce {
                    SauceLayer()
                        .padding(inset)
                        .transition(.opacity)
                }

                if hasCheese {
                    CheeseLayer(toasted: baked)
                        .padding(inset)
                        .transition(.opacity)
                }

                // Cuts sit under the toppings so nothing gets a line drawn through it.
                ForEach(Array([0.0, 60.0, 120.0].enumerated()), id: \.offset) { index, angle in
                    SliceLine(angle: angle)
                        .trim(from: 0, to: sliced ? 1 : 0)
                        .stroke(Theme.sliceInk.opacity(0.55),
                                style: StrokeStyle(lineWidth: d * 0.012, lineCap: .round))
                        .animation(.easeOut(duration: 0.4).delay(Double(index) * 0.1), value: sliced)
                }

                ForEach(toppings) { topping in
                    Group {
                        if animateToppings {
                            PoppingTopping(topping: topping, size: toppingSize)
                        } else {
                            ToppingMark(ingredient: topping.ingredient, size: toppingSize)
                                .rotationEffect(.degrees(topping.rotation))
                        }
                    }
                    .position(
                        x: topping.unitPoint.x * d,
                        y: topping.unitPoint.y * d
                    )
                }
            }
            .frame(width: d, height: d)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
        .shadow(color: Color(red: 0.47, green: 0.27, blue: 0.08).opacity(0.35),
                radius: 10, x: 0, y: 8)
    }
}
