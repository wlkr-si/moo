import Foundation

struct Feeding: Codable, Identifiable, Equatable, Sendable {
    private(set) var id = UUID()
    var side: Side
    var date: Date

}
