import Foundation

/// The next-feed reminder: one gentle notification a set time after the latest feed.
/// Refreshed after every log, undo, edit and delete, from the app, the widgets, the controls and Siri,
/// and whenever its settings change.
enum FeedReminder {
    static let id = "moo.reminder.next-feed"

    /// When the reminder should fire, or nil when it is off, there are no feeds, or the time has passed.
    static func fireDate(after last: Feeding?, settings: TimerSettings, now: Date = .now) -> Date? {
        guard settings.reminderEnabled, let last else { return nil }
        let date = last.date.addingTimeInterval(TimeInterval(settings.reminderMinutes) * 60)
        return date > now ? date : nil
    }

    static func refresh() async {
        Notifier.cancel(id)
        let settings = TimerSettings.load()
        let last = FeedingLog.last
        guard let date = fireDate(after: last, settings: settings), let last, await Notifier.isAllowed() else { return }
        await Notifier.schedule(Notifier.Note(
            id: id,
            date: date,
            title: "It's been \(MooTime.interval(minutes: settings.reminderMinutes))",
            body: "Last was \(last.side.name) at \(MooTime.clock(last.date)).",
            sound: settings.reminderSound,
            thread: "moo.reminder"
        ))
    }

    /// A sample in a few seconds, so she can see and hear it before relying on it.
    static func sendTest() async {
        let settings = TimerSettings.load()
        await Notifier.schedule(Notifier.Note(
            id: "moo.reminder.test",
            date: .now.addingTimeInterval(4),
            title: "It's been \(MooTime.interval(minutes: settings.reminderMinutes))",
            body: "Last was Left at \(MooTime.clock(.now.addingTimeInterval(TimeInterval(-settings.reminderMinutes) * 60))).",
            sound: settings.reminderSound,
            thread: "moo.reminder"
        ))
    }
}
