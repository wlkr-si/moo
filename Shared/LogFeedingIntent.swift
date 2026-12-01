import AppIntents

struct LogFeedingIntent: AppIntent {
    static let title: LocalizedStringResource = "Log Feed"
    static let supportedModes: IntentModes = .background

    @Parameter(title: "Side")
    var side: Side

    init() {}

    init(side: Side) {
        self.side = side
    }

    func perform() async throws -> some IntentResult {
        var previous: Feeding?
        try FeedingLog.log(side, replacing: &previous)
        await FeedReminder.refresh()
        return .result()
    }
}
