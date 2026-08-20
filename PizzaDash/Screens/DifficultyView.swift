import SwiftUI

/// Shift picker. Sits between the title screen and the first order so the
/// modes get room to explain themselves.
struct DifficultyView: View {
    @EnvironmentObject private var game: GameState

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 8)

            Text("Choose your shift")
                .font(Theme.display(24, .bold))
                .foregroundColor(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Text("harder shifts mean longer orders and less time")
                .font(Theme.body(12, .semibold))
                .foregroundColor(Theme.muted)
                .multilineTextAlignment(.center)
                .padding(.top, 6)

            Spacer(minLength: 22)

            VStack(spacing: 10) {
                ForEach(Difficulty.allCases) { mode in
                    DifficultyRow(
                        difficulty: mode,
                        isSelected: game.difficulty == mode
                    ) {
                        game.select(mode)
                    }
                }
            }
            .frame(maxWidth: 380)

            Spacer(minLength: 24)

            Button("Start Shift  →") {
                game.newOrder()
            }
            .buttonStyle(DashButtonStyle())
            .accessibilityHint("Starts a shift on \(game.difficulty.title) difficulty")

            Spacer(minLength: 12)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 8)
    }
}
