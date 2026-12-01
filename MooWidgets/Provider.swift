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

    func getTimeline(in context: Context, completion: @escaping (Timeline<FeedEntry>) -> Void) {
        let now = Date.now
        let last = FeedingLog.last
        let next = last?.side.other ?? .left
        var entries = [FeedEntry(date: now, last: last, next: next)]

        if let last {
            let horizon = max(last.date.addingTimeInterval(48 * 3600), now.addingTimeInterval(3600))
            var date = now
            while date < horizon {
                let elapsed = max(0, date.timeIntervalSince(last.date))
                let step: TimeInterval
                switch elapsed {
                case ..<3600: step = 60
                case ..<86400: step = 300
                default: step = 3600
                }
                date = last.date.addingTimeInterval((floor(elapsed / step) + 1) * step)
                entries.append(FeedEntry(date: date, last: last, next: next))
            }
        }

        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func sample() -> FeedEntry {
        let now = Date.now
        let last = Feeding(side: .left, date: now.addingTimeInterval(-134 * 60))
        return FeedEntry(date: now, last: last, next: .right)
    }
}
