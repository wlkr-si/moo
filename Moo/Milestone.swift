import SwiftUI

/// 100, 500 and 1,000 feeds. Each is shown once, the next time the app is open after the count is crossed.
enum Milestone: Int, Identifiable, CaseIterable {
    case hundred = 100
    case fiveHundred = 500
    case thousand = 1000

    var id: Int { rawValue }

    var line: String {
        switch self {
        case .hundred: "Legen-dairy."
        case .fiveHundred: "Cream of the crop."
        case .thousand: "Holy cow."
        }
    }

    var count: String { "\(rawValue.formatted()) feeds" }

    private static let key = "moo.milestone.shown"

    static func takeDue(count: Int) -> Milestone? {
        let defaults = UserDefaults.standard
        let shown = defaults.integer(forKey: key)
        guard let due = allCases.reversed().first(where: { count >= $0.rawValue && shown < $0.rawValue }) else { return nil }
        defaults.set(due.rawValue, forKey: key)
        return due
    }
}

struct MilestoneView: View {
    let milestone: Milestone

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var settled = false

    var body: some View {
        ZStack {
            Palette.background.ignoresSafeArea()
            SpotConfetti(settled: settled || reduceMotion)
            VStack(spacing: 10) {
                DaisyView(size: 120, interactive: false)
                Text(milestone.line).serifItalic(.title)
                    .foregroundStyle(Palette.text)
                Text(milestone.count).styled(.title3.weight(.bold), Palette.quiet)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { dismiss() }
        .presentationDetents([.medium])
        .presentationBackground(Palette.background)
        .sensoryFeedback(.success, trigger: settled)
        .onAppear { withAnimation(.easeOut(duration: 1.8)) { settled = true } }
    }
}

/// Soft hide spots that drift down once and settle.
private struct SpotConfetti: View {
    let settled: Bool

    private static let spots: [(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat, angle: Double, color: Int)] = [
        (0.08, 0.12, 16, 12, 20, 0), (0.22, 0.62, 10, 8, -10, 1),
        (0.31, 0.08, 8, 6, 40, 2), (0.12, 0.86, 20, 14, -25, 2),
        (0.44, 0.9, 9, 7, 5, 0), (0.62, 0.06, 12, 9, -30, 1),
        (0.78, 0.2, 18, 13, 15, 2), (0.9, 0.48, 10, 8, -45, 0),
        (0.7, 0.84, 16, 12, 30, 0), (0.88, 0.9, 8, 6, 0, 1),
        (0.05, 0.45, 9, 7, 60, 1), (0.95, 0.08, 7, 5, 10, 2),
    ]

    var body: some View {
        GeometryReader { geo in
            ForEach(Self.spots.indices, id: \.self) { index in
                let spot = Self.spots[index]
                Ellipse()
                    .fill(color(spot.color))
                    .frame(width: spot.width, height: spot.height)
                    .rotationEffect(.degrees(spot.angle + (settled ? 0 : 90)))
                    .position(
                        x: spot.x * geo.size.width,
                        y: spot.y * geo.size.height - (settled ? 0 : geo.size.height * 0.9)
                    )
                    .opacity(settled ? 1 : 0)
            }
        }
        .accessibilityHidden(true)
    }

    private func color(_ index: Int) -> Color {
        switch index {
        case 0: Palette.butter
        case 1: Palette.blush
        default: Palette.quiet.opacity(0.45)
        }
    }
}
