import SwiftUI
import WidgetKit

private struct NextSideProvider: ControlValueProvider {
    let previewValue = Side.left

    func currentValue() async throws -> Side {
        FeedingLog.next
    }
}

struct LogLeftControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "si.wlkr.moo.log-left", provider: NextSideProvider()) { next in
            ControlWidgetButton(action: LogFeedingIntent(side: .left)) {
                Label("Left", systemImage: next == .left ? "l.circle.fill" : "l.circle")
            }
        }
        .displayName("Left")
        .description("Log a feed on the left side.")
    }
}

struct LogRightControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "si.wlkr.moo.log-right", provider: NextSideProvider()) { next in
            ControlWidgetButton(action: LogFeedingIntent(side: .right)) {
                Label("Right", systemImage: next == .right ? "r.circle.fill" : "r.circle")
            }
        }
        .displayName("Right")
        .description("Log a feed on the right side.")
    }
}
