import SwiftUI

/// Persistent header: leave button on the left, current mode and served tally
/// on the right.
struct TopBar: View {
    let served: Int
    let difficulty: Difficulty
    var showExit: Bool = false
    var onExit: () -> Void = {}

    var body: some View {
        HStack(spacing: 8) {
            Button(action: onExit) {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Theme.muted)
                    .frame(width: 30, height: 30)
                    .background(
                        Circle().fill(Theme.paper)
                            .overlay(Circle().strokeBorder(Theme.hairline, lineWidth: 1.5))
                    )
            }
            .buttonStyle(.plain)
            .opacity(showExit ? 1 : 0)
            .disabled(!showExit)
            .accessibilityHidden(!showExit)
            .accessibilityLabel("Leave this order")
            .accessibilityHint("Returns to the title screen. Your served count is kept.")

            Spacer(minLength: 4)

            chip {
                Circle()
                    .fill(difficulty.tint)
                    .frame(width: 7, height: 7)
                Text(difficulty.title)
                    .font(Theme.display(12, .semibold))
                    .foregroundColor(Theme.ink)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Difficulty: \(difficulty.title)")

            chip {
                Text("🍕").font(.system(size: 12))
                Text("Served: \(served)")
                    .font(Theme.display(12, .semibold))
                    .foregroundColor(Theme.ink)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Pizzas served: \(served)")
        }
        .padding(.horizontal, 20)
        .padding(.top, 6)
    }

    /// Shared pill treatment for the two status chips.
    private func chip<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        HStack(spacing: 5) { content() }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                Capsule().fill(Theme.paper)
                    .overlay(Capsule().strokeBorder(Theme.hairline, lineWidth: 1.5))
            )
    }
}
