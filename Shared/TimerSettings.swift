import Foundation

/// The sound a gentle reminder makes. It always follows the silent switch.
enum ReminderSound: String, CaseIterable, Sendable, Identifiable {
    case moo, chime, none

    var id: String { rawValue }

    var name: String {
        switch self {
        case .moo: "Moo"
        case .chime: "Chime"
        case .none: "None"
        }
    }
}

/// Settings for everything in Moo that happens later: today the next-feed reminder,
/// later a feeding timer and countdowns. Lives in the App Group so the widgets,
/// controls and Siri (which log feeds outside the app) follow the same rules.
struct TimerSettings: Equatable, Sendable {
    enum Key {
        static let reminderEnabled = "timer.reminder.enabled"
        static let reminderMinutes = "timer.reminder.minutes"
        static let reminderSound = "timer.reminder.sound"
    }

    /// The intervals offered for the next-feed reminder, in minutes.
    static let reminderChoices = [120, 150, 180, 210, 240]

    var reminderEnabled = false
    var reminderMinutes = 180
    var reminderSound = ReminderSound.moo

    static var store: UserDefaults {
        UserDefaults(suiteName: "group.si.wlkr.moo") ?? .standard
    }

    static func load() -> TimerSettings {
        let store = store
        var settings = TimerSettings()
        settings.reminderEnabled = store.bool(forKey: Key.reminderEnabled)
        if let minutes = store.object(forKey: Key.reminderMinutes) as? Int, reminderChoices.contains(minutes) {
            settings.reminderMinutes = minutes
        }
        if let raw = store.string(forKey: Key.reminderSound), let sound = ReminderSound(rawValue: raw) {
            settings.reminderSound = sound
        }
        return settings
    }
}
