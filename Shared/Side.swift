import AppIntents

enum Side: String, Codable, CaseIterable, Sendable, AppEnum {
    case left, right

    var name: String { self == .left ? "Left" : "Right" }
    var letter: String { self == .left ? "L" : "R" }
    var other: Side { self == .left ? .right : .left }

    func circleSymbol(filled: Bool) -> String {
        "\(letter.lowercased()).circle\(filled ? ".fill" : "")"
    }

    func logLabel(isLast: Bool) -> String {
        isLast ? "Log \(name.lowercased()) side, last used" : "Log \(name.lowercased()) side"
    }

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Side"
    static let caseDisplayRepresentations: [Side: DisplayRepresentation] = [
        .left: "Left",
        .right: "Right",
    ]
}
