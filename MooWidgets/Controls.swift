import SwiftUI
import WidgetKit

/// Whether this control's side is the one she fed on last; that side shows the filled symbol.
private struct LastSideProvider: ControlValueProvider {
    let side: Side
    var previewValue: Bool { side == .left }

    func currentValue() async throws -> Bool {
        FeedingLog.last?.side == side
    }
}

struct LogLeftControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "si.wlkr.moo.log-left", provider: LastSideProvider(side: .left)) { isLast in
            ControlWidgetButton(action: LogFeedingIntent(side: .left)) {
                Label("Left", systemImage: isLast ? "l.circle.fill" : "l.circle")
            }
        }
        .displayName("Left")
        .description("Log a feed on the left side.")
    }
}

struct LogRightControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "si.wlkr.moo.log-right", provider: LastSideProvider(side: .right)) { isLast in
            ControlWidgetButton(action: LogFeedingIntent(side: .right)) {
                Label("Right", systemImage: isLast ? "r.circle.fill" : "r.circle")
            }
        }
        .displayName("Right")
        .description("Log a feed on the right side.")
    }
}
