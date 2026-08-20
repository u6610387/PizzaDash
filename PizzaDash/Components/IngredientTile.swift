import SwiftUI

/// One draggable ingredient in the tray.
struct IngredientTile: View {
    let ingredient: Ingredient
    /// Sauce or cheese that has already been spread — it cannot go on twice.
    var used: Bool = false
    /// No ingredient slots left in this mode.
    var locked: Bool = false
    var lifted: Bool = false

    private var isDimmed: Bool { used || locked }

    var body: some View {
        VStack(spacing: 2) {
            ZStack {
                if let emoji = ingredient.emoji {
                    Text(emoji).font(.system(size: 20))
                } else {
                    PepperoniChip().frame(width: 20, height: 20)
                }

                if locked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(Theme.muted)
                        .padding(3)
                        .background(Circle().fill(Theme.paper))
                        .offset(x: 11, y: 9)
                }
            }

            Text(ingredient.label)
                .font(Theme.body(9, .bold))
                .foregroundColor(Theme.muted)
        }
        .frame(width: 54, height: 58)
        .background(
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .fill(Theme.paper)
                .overlay(
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .strokeBorder(Theme.hairline, lineWidth: 1.5)
                )
                .shadow(color: Theme.ovenDark.opacity(isDimmed ? 0.06 : 0.18),
                        radius: 5, x: 0, y: 4)
        )
        .opacity(isDimmed ? 0.38 : 1)
        .saturation(locked ? 0.2 : 1)
        .scaleEffect(lifted ? 1.08 : 1)
        .animation(.easeOut(duration: 0.14), value: lifted)
        .animation(.easeOut(duration: 0.2), value: isDimmed)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ingredient.label)
        .accessibilityValue(accessibilityState)
        .accessibilityHint(isDimmed ? "" : "Drag onto the dough to add it")
        .accessibilityAddTraits(.isButton)
    }

    private var accessibilityState: String {
        if used { return "Already on the pizza" }
        if locked { return "Locked, no ingredient slots left" }
        return ""
    }
}

/// Compact version of an ingredient glyph, used on tickets and reminders.
struct IngredientGlyph: View {
    let ingredient: Ingredient
    var size: CGFloat = 19

    var body: some View {
        Group {
            if let emoji = ingredient.emoji {
                Text(emoji).font(.system(size: size))
            } else {
                PepperoniChip().frame(width: size, height: size)
            }
        }
    }
}

/// Pips showing how many of the mode's ingredient slots are spent.
struct IngredientSlots: View {
    let used: Int
    let limit: Int

    private var isFull: Bool { used >= limit }

    var body: some View {
        HStack(spacing: 5) {
            ForEach(Array(0..<max(limit, 1)), id: \.self) { index in
                Circle()
                    .fill(index < used ? (isFull ? Theme.sauceDark : Theme.ember) : Theme.hairline)
                    .frame(width: 8, height: 8)
            }

            Text("\(used)/\(limit)")
                .font(Theme.body(10.5, .bold))
                .foregroundColor(isFull ? Theme.sauceDark : Theme.muted)
                .padding(.leading, 2)
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: used)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Ingredient slots")
        .accessibilityValue("\(used) of \(limit) used")
    }
}
