import SwiftUI

/// The screens the experience moves through, in order.
enum Screen: Hashable {
    case start, difficulty, order, prep, oven, cut, result
}

/// Single source of truth for the whole game. Views only read from here and
/// call its methods — no rules live in the view layer.
@MainActor
final class GameState: ObservableObject {

    // MARK: Session

    @Published var screen: Screen = .start
    @Published var difficulty: Difficulty = .normal
    @Published var served: Int = 0
    @Published var order: Recipe = Recipe.all[0]

    // MARK: The pizza being built

    @Published var hasSauce: Bool = false
    @Published var hasCheese: Bool = false
    @Published var toppings: [PlacedTopping] = []

    // MARK: Clocks and outcome

    @Published var prepSecondsLeft: Int = 0
    @Published var secondsLeft: Int = Difficulty.normal.bakeSeconds
    @Published var sliced: Bool = false
    @Published var score: Int = 0
    @Published var ranOutOfTime: Bool = false

    /// The last recipe actually dealt, so the same order is not handed out
    /// twice in a row. Compared against this rather than `order`, whose
    /// starting value would otherwise be excluded from the opening draw.
    private var lastDealtName: String?

    // MARK: Derived

    var placedKinds: Set<Ingredient> {
        var kinds = Set(toppings.map(\.ingredient))
        if hasSauce  { kinds.insert(.sauce) }
        if hasCheese { kinds.insert(.cheese) }
        return kinds
    }

    var canBake: Bool { hasSauce && hasCheese }

    /// How many distinct ingredients this mode lets you put on one pizza.
    var ingredientLimit: Int { difficulty.ingredientCount }

    var slotsUsed: Int { placedKinds.count }

    var isFull: Bool { slotsUsed >= ingredientLimit }

    /// A kind already on the pizza costs no new slot, so extra pieces of a
    /// topping you have chosen are always allowed. Sauce and cheese are
    /// one-shot layers and cannot be reapplied.
    func canPlace(_ ingredient: Ingredient) -> Bool {
        if placedKinds.contains(ingredient) { return !ingredient.isLayer }
        return !isFull
    }

    var isPrepTimed: Bool { difficulty.prepSeconds != nil }

    /// 0 at the start of the bake, 1 when it comes out.
    var bakeProgress: Double {
        1 - Double(secondsLeft) / Double(difficulty.bakeSeconds)
    }

    /// 1 when the build clock is full, 0 when it expires.
    var prepProgress: Double {
        guard let total = difficulty.prepSeconds, total > 0 else { return 1 }
        return Double(prepSecondsLeft) / Double(total)
    }

    // MARK: Flow

    func go(to next: Screen) {
        withAnimation(.spring(response: 0.42, dampingFraction: 0.82)) {
            screen = next
        }
    }

    /// Title screen → shift picker.
    func chooseShift() {
        go(to: .difficulty)
    }

    func select(_ mode: Difficulty) {
        guard mode != difficulty else { return }
        Haptics.tap()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
            difficulty = mode
        }
        secondsLeft = mode.bakeSeconds
    }

    /// Leaves the current order and returns to the title. The served tally is kept.
    func quitToTitle() {
        resetDough()
        secondsLeft = difficulty.bakeSeconds
        prepSecondsLeft = 0
        Haptics.tap()
        go(to: .start)
    }

    func newOrder() {
        let pool = Recipe.pool(for: difficulty)
        var next = pool.randomElement() ?? pool[0]
        while pool.count > 1, next.name == lastDealtName {
            next = pool.randomElement() ?? pool[0]
        }
        lastDealtName = next.name
        order = next
        go(to: .order)
    }

    func startCooking() {
        resetDough()
        prepSecondsLeft = difficulty.prepSeconds ?? 0
        go(to: .prep)
    }

    func resetDough() {
        hasSauce = false
        hasCheese = false
        toppings.removeAll()
        sliced = false
        ranOutOfTime = false
    }

    // MARK: Building

    func place(_ ingredient: Ingredient, at unitPoint: CGPoint) {
        guard canPlace(ingredient) else {
            Haptics.warning()
            return
        }
        switch ingredient {
        case .sauce:
            guard !hasSauce else { return }
            withAnimation(.easeOut(duration: 0.3)) { hasSauce = true }
        case .cheese:
            guard !hasCheese else { return }
            withAnimation(.easeOut(duration: 0.3)) { hasCheese = true }
        default:
            toppings.append(
                PlacedTopping(
                    ingredient: ingredient,
                    unitPoint: GameState.clampToPie(unitPoint),
                    rotation: Double.random(in: -25...25)
                )
            )
        }
        Haptics.tap()
    }

    var canUndo: Bool { !toppings.isEmpty || hasCheese || hasSauce }

    /// Takes back the most recent addition, freeing its slot if it was the
    /// last of its kind. Without this a wrong topping would permanently burn
    /// a slot, leaving an order impossible to finish.
    func undoLastPlacement() {
        if !toppings.isEmpty {
            withAnimation(.easeOut(duration: 0.2)) { _ = toppings.removeLast() }
        } else if hasCheese {
            withAnimation(.easeOut(duration: 0.25)) { hasCheese = false }
        } else if hasSauce {
            withAnimation(.easeOut(duration: 0.25)) { hasSauce = false }
        } else {
            return
        }
        Haptics.tap(.soft)
    }

    /// Pulls a drop point back inside the sauced area so no topping ever
    /// hangs over the crust or off the edge of the pie.
    static func clampToPie(_ point: CGPoint) -> CGPoint {
        let maxRadius = 0.28
        let dx = Double(point.x) - 0.5
        let dy = Double(point.y) - 0.5
        let distance = (dx * dx + dy * dy).squareRoot()
        guard distance > maxRadius, distance > 0 else { return point }
        let scale = maxRadius / distance
        return CGPoint(x: CGFloat(0.5 + dx * scale), y: CGFloat(0.5 + dy * scale))
    }

    // MARK: Clocks

    /// Called once a second while the build screen is up on timed modes.
    func tickPrep() {
        guard screen == .prep, isPrepTimed, prepSecondsLeft > 0 else { return }
        prepSecondsLeft -= 1
        if prepSecondsLeft == 0 { prepTimeExpired() }
    }

    private func prepTimeExpired() {
        Haptics.warning()
        if canBake {
            beginBake()
        } else {
            // Nothing bakeable on the dough — the customer gives up and leaves.
            ranOutOfTime = true
            score = 1
            served += 1
            go(to: .result)
        }
    }

    func beginBake() {
        secondsLeft = difficulty.bakeSeconds
        go(to: .oven)
    }

    /// Called twice a second while the pizza is in the oven.
    func tickOven() {
        guard screen == .oven, secondsLeft > 0 else { return }
        withAnimation(.linear(duration: 0.5)) {
            secondsLeft -= 1
        }
        if secondsLeft <= 0 {
            Haptics.tap(.medium)
            go(to: .cut)
        }
    }

    func slice() {
        guard !sliced else { return }
        sliced = true
        Haptics.tap(.rigid)
    }

    // MARK: Scoring

    /// Graded on how much of the order made it onto the pizza. Because the
    /// slot count equals the order size, a perfect plate uses every slot on
    /// exactly the right things — so the score is really "how many did you
    /// get right": all of them, all but one, or worse.
    func finishOrder() {
        let placed = placedKinds
        let matched = order.need.filter { placed.contains($0) }.count
        let missing = order.need.count - matched

        switch missing {
        case 0:  score = 3
        case 1:  score = 2
        default: score = 1
        }

        served += 1
        if score == 3 { Haptics.success() } else { Haptics.tap(.medium) }
        go(to: .result)
    }

    var resultTitle: String {
        if ranOutOfTime { return "Time's up!" }
        return score == 3 ? "Nailed it!" : "Order Complete!"
    }

    var resultLine: String {
        if ranOutOfTime { return "the customer got tired of waiting" }
        switch score {
        case 3:  return "perfect plate — exactly what they ordered"
        case 2:  return "one topping off, but the customer is smiling"
        default: return "edible, but not quite the order"
        }
    }
}
