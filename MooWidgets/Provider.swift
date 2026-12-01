import Foundation
import WidgetKit

struct FeedEntry: TimelineEntry {
    let date: Date
    let last: Feeding?
    let next: Side
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> FeedEntry { sample() }

    func getSnapshot(in context: Context, completion: @escaping (FeedEntry) -> Void) {
        completion(sample())
    }

    /// Keeps the timeline short: WidgetKit renders every entry in advance, and a day of
    /// per-minute entries pushed the extension past its CPU limit on a real phone.
    /// Covers the next hour (each minute for the first 30 minutes after a feed, then every
    /// 5 minutes, then hourly after a day) and asks for a fresh timeline when it runs out.
    func getTimeline(in context: Context, completion: @escaping (Timeline<FeedEntry>) -> Void) {
        let now = Date.now
        let last = FeedingLog.last
        let next = last?.side.other ?? .left
        var entries = [FeedEntry(date: now, last: last, next: next)]

        guard let last else {
            completion(Timeline(entries: entries, policy: .never))
            return
        }

        let end = now.addingTimeInterval(3600)
        var date = now
        while true {
            let elapsed = max(0, date.timeIntervalSince(last.date))
            let step: TimeInterval
            switch elapsed {
            case ..<1800: step = 60
            case ..<86_400: step = 300
            default: step = 3600
            }
            date = last.date.addingTimeInterval((floor(elapsed / step) + 1) * step)
            guard date <= end else { break }
            entries.append(FeedEntry(date: date, last: last, next: next))
        }

        completion(Timeline(entries: entries, policy: .after(end)))
    }

    private func sample() -> FeedEntry {
        let now = Date.now
        let last = Feeding(side: .left, date: now.addingTimeInterval(-134 * 60))
        return FeedEntry(date: now, last: last, next: .right)
    }
}
