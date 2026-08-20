import SwiftUI

struct ResultView: View {
    @EnvironmentObject private var game: GameState
    @Environment(\.pizzaSize) private var pizzaSize
    @State private var starsShown = false

    /// A pizza that never made it to the oven is shown raw and uncut.
    private var wasCooked: Bool { !game.ranOutOfTime }

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 8)

            Text(game.resultTitle)
                .font(Theme.display(22, .bold))
                .foregroundColor(game.ranOutOfTime ? Theme.sauceDark : Theme.basilDark)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Spacer(minLength: 10)

            PizzaView(
                hasSauce: game.hasSauce,
                hasCheese: game.hasCheese,
                toppings: game.toppings,
                baked: wasCooked,
                sliced: wasCooked
            )
            .frame(width: pizzaSize, height: pizzaSize)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(wasCooked ? "The finished pizza" : "The unfinished pizza")

            Spacer(minLength: 10)

            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { index in
                    Text("★")
                        .font(.system(size: 26))
                        .foregroundColor(index < game.score ? Theme.ember : Theme.starIdle)
                        .scaleEffect(starsShown ? 1 : 0.1)
                        .animation(
                            .spring(response: 0.32, dampingFraction: 0.5)
                                .delay(Double(index) * 0.14),
                            value: starsShown
                        )
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Score: \(game.score) out of 3 stars")

            Text(game.resultLine)
                .font(Theme.body(13, .semibold))
                .foregroundColor(Theme.muted)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
                .frame(maxWidth: 250)
                .padding(.top, 8)

            Spacer(minLength: 12)

            Button("Next Order  →") {
                game.newOrder()
            }
            .buttonStyle(DashButtonStyle())

            Text("served today: \(game.served)  •  \(game.difficulty.title)")
                .font(Theme.body(11, .semibold))
                .foregroundColor(Theme.faint)
                .padding(.top, 12)
                .padding(.bottom, 14)
                .accessibilityLabel("\(game.served) served today on \(game.difficulty.title)")
        }
        .padding(.horizontal, 24)
        .onAppear { starsShown = true }
    }
}
