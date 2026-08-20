import SwiftUI
import Foundation

/// The build screen: drag ingredients from the tray onto the dough.
struct PrepView: View {

    @EnvironmentObject private var game: GameState
    @Environment(\.pizzaSize) private var pizzaSize

    @State private var dragging: Ingredient?
    @State private var dragPoint: CGPoint = .zero
    @State private var pizzaFrame: CGRect = .zero
    @State private var hovering = false

    // @State so the publisher is created once instead of on every re-render.
    @State private var tick = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private let boardSpace = "prep-board"
    private let columns = [GridItem(.adaptive(minimum: 52, maximum: 58), spacing: 8)]

    var body: some View {
        ZStack {
            // One centred block: no dead space up top, nothing jammed at the bottom.
            VStack(spacing: 0) {
                Spacer(minLength: 4)

                Text("Build the pizza")
                    .font(Theme.display(15, .semibold))
                    .foregroundColor(Theme.ink)

                if game.difficulty.showsTicketReminder {
                    OrderReminder(recipe: game.order)
                        .padding(.top, 10)
                }

                if game.isPrepTimed {
                    PrepTimerBar(progress: game.prepProgress, secondsLeft: game.prepSecondsLeft)
                        .padding(.top, 12)
                }

                PizzaView(
                    hasSauce: game.hasSauce,
                    hasCheese: game.hasCheese,
                    toppings: game.toppings,
                    animateToppings: true
                )
                .frame(width: pizzaSize, height: pizzaSize)
                // Measure the bare pizza square — any padding added after this
                // would skew where a dropped topping thinks it landed.
                .background(
                    GeometryReader { geo in
                        Color.clear
                            .onAppear { pizzaFrame = geo.frame(in: .named(boardSpace)) }
                            .onChange(of: geo.frame(in: .named(boardSpace))) { newValue in
                                pizzaFrame = newValue
                            }
                    }
                )
                .scaleEffect(hovering ? 1.04 : 1)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: hovering)
                .padding(.top, 14)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Pizza in progress")
                .accessibilityValue(doughDescription)

                HStack(spacing: 14) {
                    IngredientSlots(used: game.slotsUsed, limit: game.ingredientLimit)

                    Button {
                        game.undoLastPlacement()
                    } label: {
                        Image(systemName: "arrow.uturn.backward")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(Theme.muted)
                            .frame(width: 28, height: 28)
                            .background(
                                Circle().fill(Theme.paper)
                                    .overlay(Circle().strokeBorder(Theme.hairline, lineWidth: 1.5))
                            )
                    }
                    .buttonStyle(.plain)
                    .disabled(!game.canUndo)
                    .opacity(game.canUndo ? 1 : 0.3)
                    .animation(.easeOut(duration: 0.2), value: game.canUndo)
                    .accessibilityLabel("Undo last ingredient")
                    .accessibilityHint("Removes the most recent thing you added")
                }
                .padding(.top, 12)

                Text(hintText)
                    .font(Theme.body(11.5, .semibold))
                    .foregroundColor(Theme.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .padding(.top, 8)
                    .animation(.easeOut(duration: 0.2), value: hintText)

                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(Ingredient.allCases) { ingredient in
                        IngredientTile(
                            ingredient: ingredient,
                            used: isUsedUp(ingredient),
                            locked: isLocked(ingredient),
                            lifted: dragging == ingredient
                        )
                        .allowsHitTesting(game.canPlace(ingredient))
                        .gesture(dragGesture(for: ingredient))
                    }
                }
                .frame(maxWidth: 320)
                .padding(.top, 16)

                Button("Bake it  🔥") {
                    game.beginBake()
                }
                .buttonStyle(DashButtonStyle(compact: true))
                .disabled(!game.canBake)
                .opacity(game.canBake ? 1 : 0.35)
                .animation(.easeOut(duration: 0.25), value: game.canBake)
                .padding(.top, 18)
                .accessibilityHint(game.canBake
                                   ? "Sends the pizza to the oven"
                                   : "Add sauce and cheese first")

                Spacer(minLength: 4)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)

            // The piece riding under the finger.
            if let ingredient = dragging {
                ToppingMark(ingredient: ingredient, size: 34)
                    .position(dragPoint)
                    .allowsHitTesting(false)
            }
        }
        .coordinateSpace(name: boardSpace)
        .onReceive(tick) { _ in
            game.tickPrep()
        }
    }

    // MARK: - Copy

    private var hintText: String {
        if !game.hasSauce  { return "drag the sauce onto the dough first" }
        if !game.hasCheese { return "now add the cheese" }
        if game.isFull { return "all \(game.ingredientLimit) slots used — bake it" }
        if game.toppings.isEmpty {
            return game.difficulty.showsTicketReminder
                ? "add the toppings on the ticket"
                : "add the toppings you remember"
        }
        return "looking good — bake it when you're ready"
    }

    /// Spoken description of what is currently on the dough.
    private var doughDescription: String {
        var parts: [String] = []
        if game.hasSauce  { parts.append("sauce") }
        if game.hasCheese { parts.append("cheese") }
        parts.append(contentsOf: game.toppings.map { $0.ingredient.label.lowercased() })
        return parts.isEmpty ? "Bare dough" : parts.joined(separator: ", ")
    }

    private func isUsedUp(_ ingredient: Ingredient) -> Bool {
        (ingredient == .sauce && game.hasSauce) || (ingredient == .cheese && game.hasCheese)
    }

    /// Out of slots, as opposed to already spread on the pizza.
    private func isLocked(_ ingredient: Ingredient) -> Bool {
        !game.canPlace(ingredient) && !isUsedUp(ingredient)
    }

    // MARK: - Drag & drop

    private func dragGesture(for ingredient: Ingredient) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .named(boardSpace))
            .onChanged { value in
                if dragging == nil { Haptics.tap(.soft) }
                dragging = ingredient
                dragPoint = value.location
                hovering = isOnPizza(value.location)
            }
            .onEnded { value in
                let wasTap = hypot(value.translation.width, value.translation.height) < 10
                if isOnPizza(value.location) {
                    game.place(ingredient, at: unitPoint(for: value.location))
                } else if wasTap {
                    // A plain tap still works: drop it somewhere sensible on the pie.
                    game.place(ingredient, at: randomUnitPoint())
                }
                dragging = nil
                hovering = false
            }
    }

    private func isOnPizza(_ point: CGPoint) -> Bool {
        guard pizzaFrame.width > 0 else { return false }
        let center = CGPoint(x: pizzaFrame.midX, y: pizzaFrame.midY)
        return hypot(point.x - center.x, point.y - center.y) < pizzaFrame.width / 2
    }

    /// Converts a board-space point into 0...1 space inside the pizza.
    private func unitPoint(for point: CGPoint) -> CGPoint {
        guard pizzaFrame.width > 0 else { return CGPoint(x: 0.5, y: 0.5) }
        return CGPoint(
            x: (point.x - pizzaFrame.minX) / pizzaFrame.width,
            y: (point.y - pizzaFrame.minY) / pizzaFrame.height
        )
    }

    /// A point inside the sauced area, so tapped toppings never land on the crust.
    private func randomUnitPoint() -> CGPoint {
        let angle = Double.random(in: 0..<(2 * Double.pi))
        let radius = Double.random(in: 0...1).squareRoot() * 0.26
        return CGPoint(x: CGFloat(0.5 + cos(angle) * radius),
                       y: CGFloat(0.5 + sin(angle) * radius))
    }
}
