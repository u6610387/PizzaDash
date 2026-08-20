import SwiftUI

/// The three ways to play. Each mode tunes the recipe pool, the clock, and
/// how strictly an order is graded, so the same loop reads very differently.
enum Difficulty: String, CaseIterable, Identifiable, Hashable {
    case easy, normal, hard

    var id: String { rawValue }

    var title: String {
        switch self {
        case .easy:   return "Easy"
        case .normal: return "Normal"
        case .hard:   return "Hard"
        }
    }

    var symbol: String {
        switch self {
        case .easy:   return "🌿"
        case .normal: return "⭐️"
        case .hard:   return "🔥"
        }
    }

    /// The mode's rules in one line, shown on the difficulty screen.
    var detail: String {
        switch self {
        case .easy:   return "3-ingredient orders · no time limit"
        case .normal: return "4-ingredient orders · 45 seconds to build"
        case .hard:   return "5-ingredient orders · 25 seconds · order hidden"
        }
    }

    /// The exact size of every order this mode serves, and equally the number
    /// of ingredient slots on the pizza. Locking the two together means a
    /// perfect plate spends every slot precisely — no room to guess.
    var ingredientCount: Int {
        switch self {
        case .easy:   return 3
        case .normal: return 4
        case .hard:   return 5
        }
    }

    /// Seconds allowed to build the pizza, or `nil` for untimed play.
    var prepSeconds: Int? {
        switch self {
        case .easy:   return nil
        case .normal: return 45
        case .hard:   return 25
        }
    }

    /// Ticks the pizza spends in the oven.
    var bakeSeconds: Int {
        switch self {
        case .easy:   return 6
        case .normal: return 6
        case .hard:   return 5
        }
    }

    /// Whether the order is echoed on the build screen, or must be remembered.
    var showsTicketReminder: Bool { self != .hard }

    var tint: Color {
        switch self {
        case .easy:   return Theme.basilDark
        case .normal: return Theme.ember
        case .hard:   return Theme.sauceDark
        }
    }

    /// Spoken summary for VoiceOver.
    var accessibilityDescription: String {
        var parts = ["\(ingredientCount) ingredients per order"]
        if let seconds = prepSeconds {
            parts.append("\(seconds) seconds to build")
        } else {
            parts.append("no time limit")
        }
        if !showsTicketReminder { parts.append("order is not shown while building") }
        return parts.joined(separator: ", ")
    }
}
