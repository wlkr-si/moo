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
        _ = try FeedingLog.log(side)
        await FeedReminder.refresh(after: FeedingLog.last)
        return .result()
    }
}
