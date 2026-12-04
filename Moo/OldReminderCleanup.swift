import Foundation
import UserNotifications

/// Build 6 replaced the gentle next-feed reminder with the Dinner bell. On the first launch after the update
/// this cancels the old reminder's notification so it can never fire again, and drops what it left behind:
/// its settings and the moo copies it kept for notification sounds.
enum OldReminderCleanup {
    private static let doneKey = "moo.old-reminder.cleaned"
    private static let group = "group.si.wlkr.moo"

    @concurrent
    static func runOnce() async {
        guard !UserDefaults.standard.bool(forKey: doneKey) else { return }
        let ids = ["moo.reminder.next-feed", "moo.reminder.test"]
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ids)
        center.removeDeliveredNotifications(withIdentifiers: ids)
        if let settings = UserDefaults(suiteName: group) {
            for key in ["timer.reminder.enabled", "timer.reminder.minutes", "timer.reminder.sound"] {
                settings.removeObject(forKey: key)
            }
        }
        if let sounds = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group)?
            .appendingPathComponent("Library/Sounds", isDirectory: true) {
            for index in 1...12 {
                let name = String(format: "cow-%02d.caf", index)
                try? FileManager.default.removeItem(at: sounds.appendingPathComponent(name))
            }
        }
        UserDefaults.standard.set(true, forKey: doneKey)
    }
}
