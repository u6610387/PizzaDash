import SwiftUI

/// Colours and type styles for the whole app, kept in one place so screens
/// never hard-code a hex value.
enum Theme {

    // MARK: - Palette

    static let dough      = Color(red: 0.953, green: 0.851, blue: 0.643) // #F3D9A4
    static let crust      = Color(red: 0.788, green: 0.541, blue: 0.231) // #C98A3B
    static let crustDark  = Color(red: 0.612, green: 0.392, blue: 0.145) // #9C6425
    static let crustBaked = Color(red: 0.486, green: 0.306, blue: 0.114) // #7C4E1D

    static let sauce      = Color(red: 0.847, green: 0.271, blue: 0.165) // #D8452A
    static let sauceDark  = Color(red: 0.659, green: 0.196, blue: 0.094) // #A83218
    static let sauceLight = Color(red: 0.914, green: 0.380, blue: 0.231) // #E9613B

    static let cheese     = Color(red: 1.000, green: 0.914, blue: 0.659) // #FFE9A8
    static let cheeseBake = Color(red: 0.941, green: 0.745, blue: 0.447) // #F0BE72

    static let creamBG    = Color(red: 0.984, green: 0.953, blue: 0.894) // #FBF3E4
    static let creamTop   = Color(red: 1.000, green: 0.922, blue: 0.788) // #FFEBC9
    static let creamEdge  = Color(red: 0.953, green: 0.894, blue: 0.784) // #F3E4C8
    static let paper      = Color(red: 1.000, green: 0.976, blue: 0.933) // #FFF9EE

    static let basilDark  = Color(red: 0.204, green: 0.357, blue: 0.204) // #345B34
    static let ember      = Color(red: 1.000, green: 0.478, blue: 0.271) // #FF7A45
    static let emberLight = Color(red: 1.000, green: 0.757, blue: 0.369) // #FFC15E

    static let ovenDark   = Color(red: 0.227, green: 0.078, blue: 0.051) // #3A140D
    static let ovenDeep   = Color(red: 0.125, green: 0.039, blue: 0.024) // #200A06
    static let ovenMouth  = Color(red: 0.353, green: 0.114, blue: 0.071) // #5A1D12
    static let ovenGlow   = Color(red: 0.478, green: 0.165, blue: 0.086) // #7A2A16

    static let ink        = Color(red: 0.227, green: 0.180, blue: 0.133) // #3A2E22
    static let muted      = Color(red: 0.541, green: 0.478, blue: 0.392) // #8A7A64
    static let faint      = Color(red: 0.718, green: 0.663, blue: 0.549) // #B7A98C
    static let hairline   = Color(red: 0.918, green: 0.874, blue: 0.784) // #EADFC8
    static let dashLine   = Color(red: 0.851, green: 0.776, blue: 0.627) // #D9C6A0
    static let sliceInk   = Color(red: 0.420, green: 0.243, blue: 0.086) // #6B3E16
    static let starIdle   = Color(red: 0.906, green: 0.855, blue: 0.722) // #E7DAB8

    // MARK: - Backdrop

    /// The warm radial wash used behind every screen.
    @MainActor static var backdrop: some View {
        ZStack {
            creamEdge
            RadialGradient(
                colors: [creamTop, creamBG, creamEdge],
                center: UnitPoint(x: 0.5, y: -0.10),
                startRadius: 0,
                endRadius: 620
            )
        }
        .ignoresSafeArea()
    }

    // MARK: - Type

    /// Rounded display face standing in for Fredoka.
    static func display(_ size: CGFloat, _ weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }

    /// Body face standing in for Nunito.
    static func body(_ size: CGFloat, _ weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}
