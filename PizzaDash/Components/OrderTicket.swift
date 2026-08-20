import SwiftUI

/// The paper docket showing what the customer asked for.
struct OrderTicket: View {
    let number: Int
    let recipe: Recipe

    var body: some View {
        VStack(spacing: 0) {
            Text("ORDER #\(number)")
                .font(Theme.body(10.5, .heavy))
                .tracking(1.3)
                .foregroundColor(Theme.muted)

            Text(recipe.name)
                .font(Theme.display(20, .semibold))
                .foregroundColor(Theme.ink)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.8)
                .padding(.top, 4)
                .padding(.bottom, 14)

            // Sized to stay on one row even for a five-ingredient order.
            HStack(spacing: 8) {
                ForEach(recipe.need, id: \.self) { ingredient in
                    ZStack {
                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                            .fill(Theme.creamBG)
                            .overlay(
                                RoundedRectangle(cornerRadius: 11, style: .continuous)
                                    .strokeBorder(Theme.hairline, lineWidth: 1)
                            )
                        IngredientGlyph(ingredient: ingredient, size: 18)
                    }
                    .frame(width: 36, height: 36)
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 20)
        .frame(maxWidth: 280)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Theme.paper)
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(Theme.dashLine,
                                      style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
                )
                .shadow(color: Theme.ovenDark.opacity(0.22), radius: 12, x: 0, y: 8)
        )
        .rotationEffect(.degrees(-1.5))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Order \(number): \(recipe.name)")
        .accessibilityValue(recipe.need.map(\.label).joined(separator: ", "))
    }
}

/// Slim echo of the current order, shown on the build screen in the modes
/// that allow it. Hard mode hides this and makes you remember.
struct OrderReminder: View {
    let recipe: Recipe

    var body: some View {
        HStack(spacing: 6) {
            ForEach(recipe.need, id: \.self) { ingredient in
                IngredientGlyph(ingredient: ingredient, size: 15)
                    .frame(width: 26, height: 26)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Theme.paper)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .strokeBorder(Theme.hairline, lineWidth: 1)
                            )
                    )
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Order needs: \(recipe.need.map(\.label).joined(separator: ", "))")
    }
}
