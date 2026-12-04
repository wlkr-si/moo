import AlarmKit
import Foundation

/// One feed time she set in the Dinner bell, like a Clock alarm. While it is on, it rings every day at
/// `hour`:`minute`, nights included, until she turns it off. Its `id` is also its AlarmKit alarm id.
struct Bell: Identifiable, Codable, Hashable, Sendable {
    var id = UUID()
    var hour: Int
    var minute: Int
    var isOn = true

    /// The next time this bell rings after `now`, ignoring whether it is on.
    func nextRing(after now: Date, calendar: Calendar = .current) -> Date? {
        calendar.nextDate(
            after: now,
            matching: DateComponents(hour: hour, minute: minute, second: 0),
            matchingPolicy: .nextTime
        )
    }

    /// This bell's time on a plain winter day, for clock text and time pickers. Not today: on the night
    /// the clocks spring forward, 2:30 AM does not exist today and would read, and save, as 3:30.
    func date(calendar: Calendar = .current) -> Date {
        let day = calendar.date(from: DateComponents(year: 2001, month: 1, day: 2, hour: 12)) ?? .now
        return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day
    }

    /// Minutes after midnight, for sorting the list by time of day.
    var minuteOfDay: Int { hour * 60 + minute }
}

/// What a Dinner bell alarm carries to its Live Activity in the widget extension. Nothing yet:
/// every bell says the same thing. Shared so the app and the extension agree on the alarm's type.
struct BellMetadata: AlarmMetadata {}
