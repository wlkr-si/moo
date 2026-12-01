import SwiftUI
import WidgetKit

struct LockWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "si.wlkr.moo.lock", provider: Provider()) { entry in
            LockWidgetView(entry: entry)
        }
        .configurationDisplayName("Moo Lock Screen")
        .description("See the next side and the time since the last feed.")
        .supportedFamilies([.accessoryRectangular, .accessoryCircular, .accessoryInline])
        .contentMarginsDisabled()
    }
}

@MainActor
private struct LockWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: FeedEntry

    var body: some View {
        Group {
            switch family {
            case .accessoryCircular:
                circular
            case .accessoryInline:
                inline
            default:
                rectangular
            }
        }
        .fontDesign(.rounded)
        .containerBackground(for: .widget) { Color.clear }
    }

    private var rectangular: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Image("moo.cow")
                    .imageScale(.small)
                    .accessibilityHidden(true)
                if let last = entry.last {
                    Text(last.side.name)
                        .fontWeight(.bold)
                    Text("· \(MooTime.ago(since: last.date, now: entry.date))")
                        .fontWeight(.semibold)
                        .opacity(0.7)
                        .monospacedDigit()
                        .invalidatableContent()
                } else {
                    Text("\(entry.next.name) next")
                        .fontWeight(.bold)
                }
            }
            .font(.subheadline)
            .lineLimit(1)
            .minimumScaleFactor(0.75)
            .accessibilityElement(children: .combine)

            HStack(spacing: 5) {
                rectangularButton(.left)
                rectangularButton(.right)
            }
        }
        .padding(.horizontal, 1)
    }

    private func rectangularButton(_ side: Side) -> some View {
        let isNext = side == entry.next
        return Button(intent: LogFeedingIntent(side: side)) {
            ZStack {
                if isNext {
                    Capsule().fill(.primary)
                    Text(side.name)
                        .blendMode(.destinationOut)
                } else {
                    Capsule().strokeBorder(.primary, lineWidth: 1.8)
                    Text(side.name)
                }
            }
            .font(.headline.weight(.heavy))
            .compositingGroup()
            .widgetAccentable(isNext)
            .frame(maxWidth: .infinity)
            .frame(height: 46)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .invalidatableContent()
        .accessibilityLabel("Log \(side.name.lowercased()) side")
        .accessibilityHint(isNext ? "Next" : "")
    }

    private var circular: some View {
        GeometryReader { geometry in
            let diameter = min(geometry.size.width, geometry.size.height)
            HStack(spacing: 0) {
                circularHalf(.left)
                circularHalf(.right)
            }
            .frame(width: diameter, height: diameter)
            .clipShape(.circle)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .widgetURL(URL(string: "moo://log"))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(circularAccessibilityLabel)
    }

    private func circularHalf(_ side: Side) -> some View {
        let isNext = side == entry.next
        let times = entry.last.map { MooTime.circular(since: $0.date, now: entry.date) }
        return ZStack {
            if isNext {
                Rectangle().fill(.primary)
                Text(side.letter)
                    .font(.system(size: 27, weight: .heavy))
                    .blendMode(.destinationOut)
            } else {
                Rectangle().fill(.primary.opacity(0.13))
                if let times {
                    VStack(spacing: 0) {
                        Text(times.top)
                        if let bottom = times.bottom { Text(bottom) }
                    }
                    .font(.system(size: 13, weight: .bold))
                    .monospacedDigit()
                    .invalidatableContent()
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .compositingGroup()
        .widgetAccentable(isNext)
    }

    private var circularAccessibilityLabel: String {
        guard let last = entry.last else { return "\(entry.next.name) next" }
        let elapsed = MooTime.spoken(since: last.date, now: entry.date)
        return "\(entry.next.name) next, \(elapsed) since the last feed"
    }

    private var inline: some View {
        let title = "\(entry.next.name) next"
        let caption = if let last = entry.last {
            "\(title) · \(MooTime.short(since: last.date, now: entry.date))"
        } else {
            title
        }
        return Label {
            Text(caption)
                .invalidatableContent()
        } icon: {
            Image("moo.cow")
        }
    }
}
