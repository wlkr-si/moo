import AppIntents

struct MooShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: LogFeedingIntent(side: .left),
            phrases: ["\(.applicationName) left", "Log left side in \(.applicationName)"],
            shortTitle: "Log Left",
            systemImageName: "l.circle"
        )
        AppShortcut(
            intent: LogFeedingIntent(side: .right),
            phrases: ["\(.applicationName) right", "Log right side in \(.applicationName)"],
            shortTitle: "Log Right",
            systemImageName: "r.circle"
        )
    }
}
