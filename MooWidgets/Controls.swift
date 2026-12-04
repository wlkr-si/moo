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
    var body: some ControlWidgetConfiguration { logControl(.left) }
}

struct LogRightControl: ControlWidget {
    var body: some ControlWidgetConfiguration { logControl(.right) }
}

@MainActor
private func logControl(_ side: Side) -> some ControlWidgetConfiguration {
    StaticControlConfiguration(kind: "si.wlkr.moo.log-\(side.rawValue)", provider: LastSideProvider(side: side)) { isLast in
        ControlWidgetButton(action: LogFeedingIntent(side: side)) {
            Label(side.name, systemImage: side.circleSymbol(filled: isLast))
        }
    }
    .displayName(side == .left ? "Left" : "Right")
    .description(side == .left ? "Log a feed on the left side." : "Log a feed on the right side.")
}
