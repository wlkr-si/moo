import AppIntents

enum Side: String, Codable, CaseIterable, Sendable, AppEnum {
    case left, right

    var other: Side { self == .left ? .right : .left }
    var name: String { self == .left ? "Left" : "Right" }
    var letter: String { self == .left ? "L" : "R" }

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Side"
    static let caseDisplayRepresentations: [Side: DisplayRepresentation] = [
        .left: "Left",
        .right: "Right",
    ]
}
