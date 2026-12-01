import SwiftUI

/// A day as a 24-hour clock: midnight at the top, noon at the bottom, one dot per feed.
/// In History, filled means Right and an outline means Left.
struct DayRing: View {
    let feedings: [Feeding]
    /// The color behind the ring, so dots cut cleanly out of it.
    var surface: Color = Palette.background

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let radius = side / 2 - 6
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            ZStack {
                Circle()
                    .stroke(Palette.text.opacity(0.34), lineWidth: 1.8)
                    .frame(width: radius * 2, height: radius * 2)
                    .position(center)
                ForEach(0..<4, id: \.self) { quarter in
                    Capsule()
                        .fill(Palette.text.opacity(0.34))
                        .frame(width: 1.6, height: 4)
                        .offset(y: -(radius - 4.5))
                        .rotationEffect(.degrees(Double(quarter) * 90))
                        .position(center)
                }
                Text("\(feedings.count)")
                    .font(.footnote.weight(.heavy))
                    .monospacedDigit()
                    .foregroundStyle(Palette.text)
                    .position(center)
                ForEach(feedings) { feeding in
                    dot(for: feeding.side)
                        .position(point(for: feeding.date, center: center, radius: radius))
                }
            }
        }
        .accessibilityElement(children: .ignore)
    }

    private func dot(for side: Side) -> some View {
        ZStack {
            Circle().fill(surface).frame(width: 12, height: 12)
            if side == .right {
                Circle().fill(Palette.text).frame(width: 8.5, height: 8.5)
            } else {
                Circle()
                    .strokeBorder(Palette.text, lineWidth: 2.2)
                    .background(Circle().fill(surface))
                    .frame(width: 8.5, height: 8.5)
            }
        }
    }

    private func point(for date: Date, center: CGPoint, radius: CGFloat) -> CGPoint {
        let calendar = Calendar.current
        let seconds = date.timeIntervalSince(calendar.startOfDay(for: date))
        let angle = (seconds / 86_400) * 2 * .pi - .pi / 2
        return CGPoint(x: center.x + radius * cos(angle), y: center.y + radius * sin(angle))
    }
}
