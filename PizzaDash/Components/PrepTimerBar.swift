import SwiftUI

/// Countdown bar shown on the build screen in timed modes.
struct PrepTimerBar: View {
    /// 1 when full, 0 when expired.
    let progress: Double
    let secondsLeft: Int

    private var isUrgent: Bool { progress <= 0.3 }

    var body: some View {
        VStack(spacing: 5) {
            HStack {
                Text("Time left")
                    .font(Theme.body(10, .bold))
                    .foregroundColor(Theme.muted)
                Spacer()
                Text("\(secondsLeft)s")
                    .font(Theme.display(12, .semibold))
                    .foregroundColor(isUrgent ? Theme.sauceDark : Theme.muted)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.hairline)
                    Capsule()
                        .fill(isUrgent ? Theme.sauceDark : Theme.ember)
                        .frame(width: max(0, geo.size.width * CGFloat(progress)))
                }
            }
            .frame(height: 7)
        }
        .frame(maxWidth: 260)
        .animation(.linear(duration: 0.9), value: progress)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Time remaining")
        .accessibilityValue("\(secondsLeft) seconds")
    }
}
