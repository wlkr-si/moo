import AppIntents

/// "Moo, which side?" Siri says which side is next and how long ago the last feed was, without opening Moo.
/// It only reads, so it works on a locked phone.
struct WhichSideIntent: AppIntent {
    static let title: LocalizedStringResource = "Which Side Next"
    static let description = IntentDescription("Says which side is next and how long ago the last feed was.")
    static let supportedModes: IntentModes = .background
    static let authenticationPolicy: IntentAuthenticationPolicy = .alwaysAllowed

    func perform() async throws -> some IntentResult & ProvidesDialog {
        .result(dialog: "\(Self.answer(last: FeedingLog.last))")
    }

    /// "Right is next. The last feed was on the left, 2 hours, 14 minutes ago."
    static func answer(last: Feeding?, now: Date = .now) -> String {
        guard let last else { return "No feeds yet. Say Moo left or Moo right to log one." }
        let spoken = MooTime.spoken(since: last.date, now: now)
        let when = spoken == "just now" ? spoken : "\(spoken) ago"
        return "\(last.side.other.name) is next. The last feed was on the \(last.side.name.lowercased()), \(when)."
    }
}
