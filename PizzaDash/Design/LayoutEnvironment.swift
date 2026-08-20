import SwiftUI

/// The width the pizza should draw at on the current screen. `ContentView`
/// measures the available space once and publishes it here, so every screen
/// scales together instead of hard-coding sizes that overflow small devices.
private struct PizzaSizeKey: EnvironmentKey {
    static let defaultValue: CGFloat = 190
}

extension EnvironmentValues {
    var pizzaSize: CGFloat {
        get { self[PizzaSizeKey.self] }
        set { self[PizzaSizeKey.self] = newValue }
    }
}
