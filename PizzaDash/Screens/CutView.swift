import SwiftUI
import Foundation

struct CutView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.pizzaSize) private var pizzaSize

    @State private var flash = false
    @State private var ticksToResult = 0
    @State private var cutterPoint: CGPoint?

    // Held in @State so the publisher survives parent re-renders. As a plain
    // `let` it was rebuilt every time GameState published a change, which
    // tore down and restarted the subscription underneath us.
    @State private var tick = Timer.publish(every: 0.25, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            Text("Slice it up!")
                .font(Theme.display(16, .semibold))
                .foregroundColor(Theme.ink)
                .padding(.bottom, 20)

            ZStack {
                PizzaView(
                    hasSauce: game.hasSauce,
                    hasCheese: game.hasCheese,
                    toppings: game.toppings,
                    baked: true,
                    sliced: game.sliced
                )

                Circle()
                    .fill(.white)
                    .opacity(flash ? 0.75 : 0)
                    .allowsHitTesting(false)

                if let point = cutterPoint, !game.sliced {
                    Text("🔪")
                        .font(.system(size: 30))
                        .rotationEffect(.degrees(-20))
                        .position(point)
                        .allowsHitTesting(false)
                }
            }
            .frame(width: pizzaSize * 1.08, height: pizzaSize * 1.08)
            .contentShape(Circle())
            .gesture(sliceGesture)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Baked pizza")
            .accessibilityHint("Drag across the pizza to slice it")
            .accessibilityAddTraits(.allowsDirectInteraction)

            Text(game.sliced ? "sliced! 🍕" : "drag across the pizza to slice it")
                .font(Theme.body(12, .semibold))
                .foregroundColor(Theme.muted)
                .padding(.top, 22)
                .animation(.easeOut(duration: 0.2), value: game.sliced)

            Spacer()
        }
        .padding(.horizontal, 24)
        .onReceive(tick) { _ in
            // Fade the cut flash on the tick after it was raised. Both halves
            // of the fade cannot happen in one run loop or SwiftUI only ever
            // renders the final value and the flash is never seen.
            if flash {
                withAnimation(.easeOut(duration: 0.4)) { flash = false }
            }
            guard ticksToResult > 0 else { return }
            ticksToResult -= 1
            if ticksToResult == 0 { game.finishOrder() }
        }
    }

    private var sliceGesture: some Gesture {
        DragGesture(minimumDistance: 4)
            .onChanged { value in
                guard !game.sliced else { return }
                cutterPoint = value.location
            }
            .onEnded { value in
                cutterPoint = nil
                guard !game.sliced else { return }
                let travelled = hypot(value.translation.width, value.translation.height)
                guard travelled > 35 else { return }
                cut()
            }
    }

    private func cut() {
        game.slice()
        flash = true        // faded back out by the next timer tick
        ticksToResult = 4   // ~1 second at 0.25s per tick
    }
}
