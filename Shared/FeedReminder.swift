import Foundation

/// The next-feed reminder: one gentle notification a set time after the latest feed.
/// Refreshed after every log, undo, edit and delete, from the app, the widgets, the controls and Siri,
/// and whenever its settings change.
enum FeedReminder {
    private static let id = "moo.reminder.next-feed"

    /// When the reminder should fire, or nil when it is off, there are no feeds, or the time has passed.
    static func fireDate(after last: Feeding?, settings: TimerSettings, now: Date = .now) -> Date? {
        guard settings.reminderEnabled, let last else { return nil }
        let date = last.date.addingTimeInterval(TimeInterval(settings.reminderMinutes) * 60)
        return date > now ? date : nil
    }

    static func refresh(after last: Feeding?) async {
        Notifier.cancel(id)
        let settings = TimerSettings.load()
        guard let date = fireDate(after: last, settings: settings), let last, await Notifier.isAllowed() else { return }
        await schedule(id, at: date, side: last.side, since: last.date, settings: settings)
    }

    /// A sample in a few seconds, so she can see and hear it before relying on it.
    static func sendTest() async {
        let settings = TimerSettings.load()
        let date = Date.now.addingTimeInterval(4)
        let last = Date.now.addingTimeInterval(TimeInterval(-settings.reminderMinutes) * 60)
        await schedule("moo.reminder.test", at: date, side: .left, since: last, settings: settings)
    }

    private static func schedule(_ id: String, at date: Date, side: Side, since last: Date, settings: TimerSettings) async {
        await Notifier.schedule(
            id: id, at: date,
            title: "It's been \(MooTime.interval(minutes: settings.reminderMinutes))",
            body: "Last was \(side.name) at \(MooTime.clock(last)).",
            sound: settings.reminderSound
        )
    }
}
