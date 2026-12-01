import SwiftUI
import WidgetKit

struct HomeWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "si.wlkr.moo.home", provider: Provider()) { entry in
            HomeWidgetView(entry: entry)
        }
        .configurationDisplayName("Moo")
        .description("See the last feed and log either side.")
        .supportedFamilies([.systemSmall])
    }
}

@MainActor
private struct HomeWidgetView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.widgetRenderingMode) private var renderingMode
    let entry: FeedEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 4) {
                Image("moo.cow")
                    .imageScale(.small)
                    .accessibilityHidden(true)
                Text(entry.last.map(MooTime.lastLine) ?? "\(entry.next.name) next")
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .invalidatableContent()
            }
            .font(.caption.bold())
            .foregroundStyle(Palette.quiet)

            if let last = entry.last {
                hero(last)
            }
            Spacer(minLength: 0)
            HStack(spacing: 5) {
                button(.left)
                button(.right)
            }
        }
        .fontDesign(.rounded)
        .containerBackground(for: .widget) {
            Palette.background
                .overlay(alignment: .topTrailing) {
                    hideSpot
                        .fill(colorScheme == .dark ? Palette.card : Palette.next)
                        .frame(width: 39, height: 39)
                }
        }
    }

    private func hero(_ last: Feeding) -> some View {
        let time = MooTime.hero(since: last.date, now: entry.date)
        return HStack(alignment: .firstTextBaseline, spacing: 3) {
            Text(time.value)
                .font(.title.weight(.heavy))
                .foregroundStyle(Palette.text)
                .monospacedDigit()
                .contentTransition(.numericText())
            if time.showsAgo {
                Text("ago")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Palette.quiet)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .invalidatableContent()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(MooTime.spoken(since: last.date, now: entry.date)) since the last feed, \(last.side.name) side")
    }

    private func button(_ side: Side) -> some View {
        let isNext = side == entry.next
        let fullColor = renderingMode == .fullColor
        let shape = RoundedRectangle(cornerRadius: 19)
        return Button(intent: LogFeedingIntent(side: side)) {
            VStack(spacing: 1) {
                if isNext {
                    Text("Next")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Palette.onNext.opacity(0.7))
                }
                Text(side.name)
                    .font(.callout.bold())
                    .foregroundStyle(isNext ? Palette.onNext : Palette.text)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.75)
            .frame(maxWidth: .infinity)
            .frame(height: 62)
            .blendMode(isNext && !fullColor ? .destinationOut : .normal)
            .background {
                if isNext {
                    shape.fill(fullColor ? Palette.next : .primary)
                } else {
                    if fullColor { shape.fill(Palette.card) }
                    shape.strokeBorder(fullColor ? Palette.hairline : .primary, lineWidth: 1.5)
                }
            }
            .compositingGroup()
            .contentShape(shape)
            .widgetAccentable(isNext)
        }
        .buttonStyle(.plain)
        .invalidatableContent()
        .accessibilityLabel("Log \(side.name.lowercased()) side")
        .accessibilityHint(isNext ? "Next" : "")
    }

    private var hideSpot: Path {
        Path { path in
            path.move(to: CGPoint(x: 1, y: 0))
            path.addQuadCurve(to: CGPoint(x: 12, y: 16), control: CGPoint(x: 5, y: 12))
            path.addCurve(to: CGPoint(x: 39, y: 35), control1: CGPoint(x: 24, y: 19), control2: CGPoint(x: 21, y: 36))
            path.addLine(to: CGPoint(x: 39, y: 0))
            path.closeSubpath()
        }
    }
}
