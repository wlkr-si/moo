import Foundation

struct Feeding: Codable, Identifiable, Hashable, Sendable {
    let id: UUID
    var side: Side
    var date: Date

    init(id: UUID = UUID(), side: Side, date: Date) {
        self.id = id
        self.side = side
        self.date = date
    }
}
