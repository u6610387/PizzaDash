import Foundation

/// A customer order: a name and the exact set of ingredients it calls for.
///
/// Every recipe counts sauce and cheese among its ingredients, so a
/// "three-ingredient" pizza is sauce, cheese, and one topping. Each difficulty
/// serves one size only — see `pool(for:)`.
struct Recipe: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let need: [Ingredient]

    /// Total ingredients, layers included.
    var size: Int { need.count }

    // MARK: - The menu

    /// Three ingredients: sauce, cheese, and a single topping. Served on Easy.
    static let short: [Recipe] = [
        Recipe(name: "Margherita Classica", need: [.sauce, .cheese, .basil]),
        Recipe(name: "Funghi Forest",       need: [.sauce, .cheese, .mushroom]),
        Recipe(name: "Diavola Piccante",    need: [.sauce, .cheese, .chili]),
        Recipe(name: "Pepperoni Party",     need: [.sauce, .cheese, .pepperoni]),
        Recipe(name: "Aloha Tropicale",     need: [.sauce, .cheese, .pineapple]),
        Recipe(name: "Oliva Semplice",      need: [.sauce, .cheese, .olive]),
        Recipe(name: "Dolce di Mais",       need: [.sauce, .cheese, .corn])
    ]

    /// Four ingredients: two toppings over the base. Served on Normal.
    static let medium: [Recipe] = [
        Recipe(name: "Capricciosa",         need: [.sauce, .cheese, .mushroom, .olive]),
        Recipe(name: "Fuoco Verde",         need: [.sauce, .cheese, .chili, .basil]),
        Recipe(name: "Orto d'Estate",       need: [.sauce, .cheese, .olive, .corn]),
        Recipe(name: "Boscaiola",           need: [.sauce, .cheese, .mushroom, .pepperoni]),
        Recipe(name: "Isola Dolce",         need: [.sauce, .cheese, .pineapple, .corn]),
        Recipe(name: "Diavola Doppia",      need: [.sauce, .cheese, .pepperoni, .chili]),
        Recipe(name: "Verde Mediterraneo",  need: [.sauce, .cheese, .basil, .olive])
    ]

    /// Five ingredients: three toppings over the base. Served on Hard.
    static let long: [Recipe] = [
        Recipe(name: "Quattro Stagioni",    need: [.sauce, .cheese, .mushroom, .olive, .basil]),
        Recipe(name: "Nonna's Everything",  need: [.sauce, .cheese, .pepperoni, .mushroom, .chili]),
        Recipe(name: "Vulcano",             need: [.sauce, .cheese, .chili, .pepperoni, .olive]),
        Recipe(name: "Giardiniera",         need: [.sauce, .cheese, .mushroom, .olive, .corn]),
        Recipe(name: "Tropicale Piccante",  need: [.sauce, .cheese, .pineapple, .chili, .basil]),
        Recipe(name: "Contadina",           need: [.sauce, .cheese, .corn, .mushroom, .basil]),
        Recipe(name: "Festa del Paese",     need: [.sauce, .cheese, .pepperoni, .pineapple, .corn])
    ]

    /// Every recipe on the menu, shortest first.
    static let all: [Recipe] = short + medium + long

    /// The recipes a mode serves. Sizes are locked, not capped: Easy only ever
    /// deals three-ingredient orders, Normal only four, Hard only five — so the
    /// mode's ingredient slots are always spent exactly.
    static func pool(for difficulty: Difficulty) -> [Recipe] {
        let match = all.filter { $0.size == difficulty.ingredientCount }
        // Defensive: a mode set to a size we do not stock still gets something
        // buildable rather than an empty pool.
        return match.isEmpty ? short : match
    }
}
