import SwiftUI

/// Root of the app: owns the game state, draws the persistent header, and
/// routes between the six screens.
struct ContentView: View {
    @StateObject private var game = GameState()

    var body: some View {
        ZStack {
            Theme.backdrop

            VStack(spacing: 0) {
                TopBar(
                    served: game.served,
                    difficulty: game.difficulty,
                    showExit: game.screen != .start,
                    onExit: { game.quitToTitle() }
                )

                GeometryReader { geo in
                    ZStack {
                        switch game.screen {
                        case .start:      StartView().transition(screenTransition)
                        case .difficulty: DifficultyView().transition(screenTransition)
                        case .order:      OrderView().transition(screenTransition)
                        case .prep:       PrepView().transition(screenTransition)
                        case .oven:       OvenView().transition(screenTransition)
                        case .cut:        CutView().transition(screenTransition)
                        case .result:     ResultView().transition(screenTransition)
                        }
                    }
                    .frame(width: geo.size.width, height: geo.size.height)
                    .environment(\.pizzaSize, pizzaSize(in: geo.size))
                }
            }
            .frame(maxWidth: 460)
        }
        .environmentObject(game)
        .preferredColorScheme(.light)
    }

    /// The build screen is the tightest layout (pizza + tray + button), so the
    /// pizza is sized off whichever dimension runs out first, then capped.
    private func pizzaSize(in size: CGSize) -> CGFloat {
        let byWidth = size.width * 0.58
        let byHeight = size.height * 0.28
        return max(115, min(230, min(byWidth, byHeight)))
    }

    private var screenTransition: AnyTransition {
        .asymmetric(
            insertion: .opacity.combined(with: .offset(y: 16)).combined(with: .scale(scale: 0.98)),
            removal: .opacity.combined(with: .scale(scale: 0.98))
        )
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
