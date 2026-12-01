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

    static func due(count: Int) -> Milestone? {
        let shown = UserDefaults.standard.integer(forKey: key)
        return allCases.reversed().first { count >= $0.rawValue && shown < $0.rawValue }
    }

    static func markShown(_ milestone: Milestone) {
        let shown = UserDefaults.standard.integer(forKey: key)
        UserDefaults.standard.set(max(shown, milestone.rawValue), forKey: key)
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
                Text(milestone.line)
                    .font(.title)
                    .fontDesign(.serif)
                    .italic()
                    .foregroundStyle(Palette.text)
                Text(milestone.count)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Palette.quiet)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { dismiss() }
        .presentationDetents([.medium])
        .presentationBackground(Palette.background)
        .sensoryFeedback(.success, trigger: settled)
        .onAppear {
            withAnimation(.easeOut(duration: 1.8)) { settled = true }
        }
    }
}

/// Soft hide spots that drift down once and settle.
private struct SpotConfetti: View {
    let settled: Bool

    private struct Spot {
        let x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat, angle: Double, color: Int
    }

    private let spots: [Spot] = [
        .init(x: 0.08, y: 0.12, w: 16, h: 12, angle: 20, color: 0), .init(x: 0.22, y: 0.62, w: 10, h: 8, angle: -10, color: 1),
        .init(x: 0.31, y: 0.08, w: 8, h: 6, angle: 40, color: 2), .init(x: 0.12, y: 0.86, w: 20, h: 14, angle: -25, color: 2),
        .init(x: 0.44, y: 0.9, w: 9, h: 7, angle: 5, color: 0), .init(x: 0.62, y: 0.06, w: 12, h: 9, angle: -30, color: 1),
        .init(x: 0.78, y: 0.2, w: 18, h: 13, angle: 15, color: 2), .init(x: 0.9, y: 0.48, w: 10, h: 8, angle: -45, color: 0),
        .init(x: 0.7, y: 0.84, w: 16, h: 12, angle: 30, color: 0), .init(x: 0.88, y: 0.9, w: 8, h: 6, angle: 0, color: 1),
        .init(x: 0.05, y: 0.45, w: 9, h: 7, angle: 60, color: 1), .init(x: 0.95, y: 0.08, w: 7, h: 5, angle: 10, color: 2),
    ]

    var body: some View {
        GeometryReader { geo in
            ForEach(spots.indices, id: \.self) { index in
                let spot = spots[index]
                Ellipse()
                    .fill(color(spot.color))
                    .frame(width: spot.w, height: spot.h)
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
