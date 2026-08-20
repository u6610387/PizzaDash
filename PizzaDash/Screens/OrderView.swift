import SwiftUI

struct OrderView: View {
    @EnvironmentObject private var game: GameState

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            OrderTicket(number: game.served + 1, recipe: game.order)

            Button("Start Cooking  →") {
                game.startCooking()
            }
            .buttonStyle(DashButtonStyle())

            Spacer()
        }
        .padding(.horizontal, 24)
    }
}
