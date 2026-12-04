import Foundation
import Observation
import OSLog

@MainActor
@Observable
final class FeedStore {
    private(set) var feedings: [Feeding] = []
    private(set) var now = Date.now
    var saveFailed = false
    var last: Feeding? { feedings.first }

    @ObservationIgnored private var changeTask: Task<Void, Never>?
    @ObservationIgnored private var clockTask: Task<Void, Never>?

    private static let logger = Logger(subsystem: "si.wlkr.moo", category: "FeedStore")

    init() {
        let changes = FeedingLog.changes()
        reload()
        changeTask = Task { [weak self] in
            for await _ in changes { self?.reload(fromNotification: true) }
        }
        clockTask = Task { [weak self] in
            while (try? await Task.sleep(for: .seconds(30))) != nil {
                self?.now = .now
            }
        }
    }

    deinit {
        changeTask?.cancel()
        clockTask?.cancel()
    }

    func reload(fromNotification: Bool = false) {
        let updated = FeedingLog.all()
        // The app already refreshed after its own write. A coalesced notification can still contain a newer feed.
        let refreshReminder = !fromNotification || updated.first != last
        if updated != feedings { feedings = updated }
        now = .now
        if refreshReminder { Task { await FeedReminder.refresh(after: last) } }
    }

    func log(_ side: Side) -> () -> Void {
        guard let entry = save({ try FeedingLog.log(side) }) else { return {} }
        return { [weak self] in
            self?.save { try FeedingLog.undo(entry.feeding, restoring: entry.replaced) }
        }
    }

    func edit(id: UUID, replacement: Feeding? = nil) {
        FeedingLog.edit(id: id, replacement: replacement)
        reload()
    }

    @discardableResult
    private func save<Value>(_ change: () throws -> Value) -> Value? {
        defer { reload() }
        do {
            return try change()
        } catch {
            saveFailed = true
            Self.logger.error("Could not save the feeding log: \(error.localizedDescription, privacy: .private)")
            return nil
        }
    }
}
