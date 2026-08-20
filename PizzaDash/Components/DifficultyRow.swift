import SwiftUI

/// One selectable mode on the difficulty screen. Laid out full width so the
/// mode's actual rules fit, rather than being squeezed into a chip.
struct DifficultyRow: View {
    let difficulty: Difficulty
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .fill(isSelected ? difficulty.tint : Theme.creamBG)
                    Text(difficulty.symbol)
                        .font(.system(size: 22))
                }
                .frame(width: 48, height: 48)

                VStack(alignment: .leading, spacing: 3) {
                    Text(difficulty.title)
                        .font(Theme.display(17, .semibold))
                        .foregroundColor(Theme.ink)

                    Text(difficulty.detail)
                        .font(Theme.body(11, .semibold))
                        .foregroundColor(Theme.muted)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 4)

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundColor(isSelected ? difficulty.tint : Theme.hairline)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Theme.paper)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(isSelected ? difficulty.tint : Theme.hairline,
                                          lineWidth: isSelected ? 2 : 1.5)
                    )
                    .shadow(color: Theme.ovenDark.opacity(isSelected ? 0.22 : 0.10),
                            radius: isSelected ? 10 : 5,
                            x: 0, y: isSelected ? 7 : 3)
            )
            .scaleEffect(isSelected ? 1.02 : 1)
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3, dampingFraction: 0.72), value: isSelected)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(difficulty.title) mode")
        .accessibilityValue(difficulty.accessibilityDescription)
        .accessibilityHint("Selects this difficulty")
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}
