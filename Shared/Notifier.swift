import Foundation
import UserNotifications

/// The only code that talks to the notification system. The next-feed reminder uses it today;
/// a feeding timer and countdowns will use the same notes later.
enum Notifier {
    /// One notification Moo wants to show.
    struct Note: Sendable {
        var id: String
        var date: Date
        var title: String
        var body: String
        var sound: ReminderSound
        var showsDaisy = true
        var thread = "moo"
    }

    static func isAllowed() async -> Bool {
        let status = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
        return status == .authorized || status == .provisional || status == .ephemeral
    }

    static func isDenied() async -> Bool {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus == .denied
    }

    /// Asks once. Returns whether Moo may notify.
    @discardableResult
    static func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
    }

    static func schedule(_ note: Note) async {
        let content = UNMutableNotificationContent()
        content.title = note.title
        content.body = note.body
        content.threadIdentifier = note.thread
        content.interruptionLevel = .active
        content.sound = sound(note.sound)
        if note.showsDaisy, let attachment = daisyAttachment() {
            content.attachments = [attachment]
        }
        let seconds = max(1, note.date.timeIntervalSinceNow)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        try? await UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: note.id, content: content, trigger: trigger))
    }

    static func cancel(_ id: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }

    private static func sound(_ choice: ReminderSound) -> UNNotificationSound? {
        switch choice {
        case .moo: UNNotificationSound(named: UNNotificationSoundName(String(format: "cow-%02d.caf", Int.random(in: 1...12))))
        case .chime: .default
        case .none: nil
        }
    }

    /// Daisy's face beside the text. The system moves attachment files, so it gets a fresh copy each time.
    private static func daisyAttachment() -> UNNotificationAttachment? {
        guard let source = Bundle.main.url(forResource: "daisy-note", withExtension: "png") else { return nil }
        let copy = FileManager.default.temporaryDirectory.appendingPathComponent("daisy-\(UUID().uuidString).png")
        guard (try? FileManager.default.copyItem(at: source, to: copy)) != nil else { return nil }
        return try? UNNotificationAttachment(identifier: "daisy", url: copy)
    }

    /// Notification sounds are looked up in the app and in the App Group's Library/Sounds.
    /// Copying the moos there lets reminders scheduled from the widgets find them too.
    static func installSounds() {
        guard let group = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.si.wlkr.moo") else { return }
        let folder = group.appendingPathComponent("Library/Sounds", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        for index in 1...12 {
            let name = String(format: "cow-%02d", index)
            let target = folder.appendingPathComponent(name + ".caf")
            guard !FileManager.default.fileExists(atPath: target.path),
                  let source = Bundle.main.url(forResource: name, withExtension: "caf") else { continue }
            try? FileManager.default.copyItem(at: source, to: target)
        }
    }
}
