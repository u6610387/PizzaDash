import SwiftUI

/// Everything that can go on a pizza. Sauce and cheese paint a whole layer;
/// the rest drop as individual pieces wherever the player releases them.
enum Ingredient: String, CaseIterable, Identifiable, Hashable {
    case sauce, cheese, basil, mushroom, chili, pepperoni, olive, pineapple, corn

    var id: String { rawValue }

    var label: String {
        switch self {
        case .sauce:     return "Sauce"
        case .cheese:    return "Cheese"
        case .basil:     return "Basil"
        case .mushroom:  return "Mushroom"
        case .chili:     return "Chili"
        case .pepperoni: return "Pepperoni"
        case .olive:     return "Olive"
        case .pineapple: return "Pineapple"
        case .corn:      return "Corn"
        }
    }

    /// Pepperoni is drawn by hand; everything else uses an emoji glyph.
    var emoji: String? {
        switch self {
        case .sauce:     return "🍅"
        case .cheese:    return "🧀"
        case .basil:     return "🌿"
        case .mushroom:  return "🍄"
        case .chili:     return "🌶️"
        case .olive:     return "🫒"
        case .pineapple: return "🍍"
        case .corn:      return "🌽"
        case .pepperoni: return nil
        }
    }

    /// Sauce and cheese cover the pie rather than landing as one piece.
    var isLayer: Bool { self == .sauce || self == .cheese }
}

/// A topping dropped onto the dough.
struct PlacedTopping: Identifiable, Hashable {
    let id = UUID()
    let ingredient: Ingredient
    /// Position in unit space (0...1) relative to the pizza's bounding box,
    /// so the same topping redraws correctly at any pizza size.
    let unitPoint: CGPoint
    let rotation: Double
}
