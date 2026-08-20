import SwiftUI

struct OvenView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.pizzaSize) private var pizzaSize

    @State private var flicker = false
    @State private var sizzle = false

    // @State so the publisher is created once. As a plain `let` it was rebuilt
    // on every parent re-render — which here is every tick of the bake itself.
    @State private var tick = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

    /// Keeps the whole oven inside the screen on smaller devices.
    private var scale: CGFloat { min(1, max(0.72, pizzaSize / 190)) }

    private var ovenWidth: CGFloat { 224 * scale }
    private var ovenHeight: CGFloat { 176 * scale }

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 8)

            Text("Into the wood oven…")
                .font(Theme.display(16, .semibold))
                .foregroundColor(Theme.ink)
                .padding(.bottom, 28)

            oven

            hearthSlab

            timer
                .padding(.top, 30)

            Text("real judging runs about three minutes — this bake is sped up so you can see the whole loop")
                .font(Theme.body(11.5, .semibold))
                .foregroundColor(Theme.muted)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .frame(maxWidth: 250)
                .padding(.top, 26)

            Spacer(minLength: 8)
        }
        .padding(.horizontal, 24)
        .onReceive(tick) { _ in
            game.tickOven()
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.45).repeatForever(autoreverses: true)) {
                flicker = true
            }
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                sizzle = true
            }
        }
    }

    // MARK: - The oven

    private var oven: some View {
        ZStack {
            // Brick dome
            OvenArch()
                .fill(
                    LinearGradient(colors: [Theme.ovenDark, Theme.ovenDeep],
                                   startPoint: .top, endPoint: .bottom)
                )
                .overlay(
                    OvenArch()
                        .stroke(Color.black.opacity(0.35), lineWidth: 3 * scale)
                )

            // Fire cavity
            OvenArch()
                .fill(
                    RadialGradient(
                        colors: [Theme.ovenGlow, Theme.ovenMouth, Color(red: 0.20, green: 0.07, blue: 0.04)],
                        center: UnitPoint(x: 0.5, y: 0.85),
                        startRadius: 2,
                        endRadius: 130 * scale
                    )
                )
                .padding(EdgeInsets(top: 15 * scale, leading: 17 * scale,
                                    bottom: 17 * scale, trailing: 17 * scale))

            // Everything burning inside
            ZStack {
                // ember glow across the floor
                Ellipse()
                    .fill(Theme.ember.opacity(flicker ? 0.55 : 0.32))
                    .frame(width: ovenWidth * 0.62, height: 26 * scale)
                    .blur(radius: 12 * scale)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, 24 * scale)

                HStack(spacing: 46 * scale) {
                    flame(delay: 0)
                    flame(delay: 1)
                    flame(delay: 2)
                }
                .frame(maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 20 * scale)

                PizzaView(
                    hasSauce: game.hasSauce,
                    hasCheese: game.hasCheese,
                    toppings: game.toppings,
                    baked: game.bakeProgress > 0.55
                )
                .frame(width: 74 * scale, height: 74 * scale)
                .brightness(sizzle ? 0.05 : 0)
                .offset(y: -6 * scale)
            }
            .padding(EdgeInsets(top: 15 * scale, leading: 17 * scale,
                                bottom: 17 * scale, trailing: 17 * scale))
        }
        .frame(width: ovenWidth, height: ovenHeight)
        .shadow(color: .black.opacity(0.4), radius: 16 * scale, x: 0, y: 12 * scale)
    }

    /// The stone shelf the oven sits on — grounds the shape.
    private var hearthSlab: some View {
        RoundedRectangle(cornerRadius: 5 * scale, style: .continuous)
            .fill(
                LinearGradient(colors: [Theme.crust, Theme.crustDark],
                               startPoint: .top, endPoint: .bottom)
            )
            .frame(width: ovenWidth * 1.06, height: 12 * scale)
            .shadow(color: .black.opacity(0.25), radius: 6, x: 0, y: 5)
    }

    private func flame(delay: Int) -> some View {
        FlameShape()
            .fill(
                LinearGradient(
                    colors: [Theme.emberLight, Theme.ember, Theme.sauce.opacity(0.65)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(width: 15 * scale, height: 26 * scale)
            .scaleEffect(y: flicker ? 1.22 : 0.86, anchor: .bottom)
            .opacity(flicker ? 1 : 0.7)
            .blur(radius: 0.6)
            .animation(
                .easeInOut(duration: 0.45 + Double(delay) * 0.12).repeatForever(autoreverses: true),
                value: flicker
            )
    }

    // MARK: - Timer, on its own below the oven

    private var timer: some View {
        ZStack {
            Circle()
                .stroke(Theme.hairline, lineWidth: 6)
            Circle()
                .trim(from: 0, to: max(0.001, 1 - game.bakeProgress))
                .stroke(Theme.ember, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(max(game.secondsLeft, 0))")
                .font(Theme.display(20, .bold))
                .foregroundColor(Theme.sauceDark)
        }
        .frame(width: 58, height: 58)
    }
}
