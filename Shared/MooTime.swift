import Foundation

enum MooTime {
    static func hero(since date: Date, now: Date = .now) -> (value: String, showsAgo: Bool) {
        (short(since: date, now: now), minutes(since: date, now: now) > 0)
    }

    static func ago(since date: Date, now: Date = .now) -> String {
        let minutes = minutes(since: date, now: now)
        if minutes == 0 { return "now" }
        if minutes < 1440 { return "\(short(since: date, now: now)) ago" }

        let calendar = Calendar.current
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: now),
           calendar.isDate(date, inSameDayAs: yesterday) {
            return "Yesterday \(clock(date))"
        }
        return date.formatted(date: .abbreviated, time: .shortened)
    }

    static func short(since date: Date, now: Date = .now) -> String {
        let minutes = minutes(since: date, now: now)
        switch minutes {
        case 0: return "now"
        case 1..<60: return "\(minutes)m"
        case 60..<1440: return "\(minutes / 60)h \(minutes % 60)m"
        default: return "\(minutes / 1440)d \((minutes % 1440) / 60)h"
        }
    }

    static func circular(since date: Date, now: Date = .now) -> (top: String, bottom: String?) {
        let minutes = minutes(since: date, now: now)
        switch minutes {
        case 0: return ("now", nil)
        case 1..<60: return ("\(minutes)m", nil)
        case 60..<600: return ("\(minutes / 60)h", "\(minutes % 60)m")
        case 600..<1440: return ("\(minutes / 60)h", nil)
        default: return ("\(minutes / 1440)d", nil)
        }
    }

    static func clock(_ date: Date) -> String {
        date.formatted(date: .omitted, time: .shortened)
    }

    static func lastLine(_ feeding: Feeding) -> String {
        "\(feeding.side.name) · \(clock(feeding.date))"
    }

    static func spoken(since date: Date, now: Date = .now) -> String {
        let elapsed = minutes(since: date, now: now)
        guard elapsed > 0 else { return "just now" }
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = elapsed < 1440 ? [.hour, .minute] : [.day, .hour]
        formatter.unitsStyle = .full
        formatter.zeroFormattingBehavior = .dropAll
        return formatter.string(from: Double(elapsed * 60)) ?? short(since: date, now: now)
    }

    private static func minutes(since date: Date, now: Date) -> Int {
        Int(max(0, now.timeIntervalSince(date)) / 60)
    }
}
