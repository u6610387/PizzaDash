import SwiftUI

struct StartView: View {
    @EnvironmentObject private var game: GameState
    @State private var bob = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            Text("🍕")
                .font(.system(size: 62))
                .rotationEffect(.degrees(bob ? 4 : -4))
                .offset(y: bob ? -8 : 0)
                .shadow(color: Theme.crust.opacity(0.35), radius: 10, x: 0, y: 6)
                .accessibilityHidden(true)
                .onAppear {
                    withAnimation(.easeInOut(duration: 1.3).repeatForever(autoreverses: true)) {
                        bob = true
                    }
                }

            Text("Pizza Dash")
                .font(Theme.display(38, .bold))
                .foregroundColor(Theme.basilDark)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.top, 20)
                .padding(.bottom, 32)

            Button("Open the Shop") {
                game.chooseShift()
            }
            .buttonStyle(DashButtonStyle())
            .accessibilityHint("Goes to the difficulty picker")

            Spacer()
        }
        .padding(.horizontal, 24)
    }
}
