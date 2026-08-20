import SwiftUI

/// Chunky sauce-red button with a pressable 3D lip.
struct DashButtonStyle: ButtonStyle {
    var ghost: Bool = false
    var compact: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        let lip: CGFloat = ghost ? 0 : (compact ? 6 : 8)
        let radius: CGFloat = compact ? 14 : 16

        return configuration.label
            .font(Theme.display(compact ? 15 : 17, .semibold))
            .foregroundColor(ghost ? Theme.sauceDark : Theme.paper)
            .padding(.horizontal, compact ? 22 : 28)
            .padding(.vertical, compact ? 12 : 14)
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(ghost
                          ? AnyShapeStyle(Color.clear)
                          : AnyShapeStyle(LinearGradient(colors: [Theme.sauceLight, Theme.sauceDark],
                                                         startPoint: .top, endPoint: .bottom)))
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(Theme.sauceDark, lineWidth: ghost ? 2 : 0)
            )
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Theme.sauceDark)
                    .offset(y: configuration.isPressed ? 2 : lip)
                    .opacity(ghost ? 0 : 1)
            )
            .offset(y: configuration.isPressed ? (ghost ? 2 : lip - 2) : 0)
            .shadow(color: Theme.sauceDark.opacity(ghost ? 0 : 0.45),
                    radius: configuration.isPressed ? 5 : 14,
                    x: 0, y: configuration.isPressed ? 3 : 10)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
