import Foundation
import Observation
import OSLog

@MainActor
@Observable
final class FeedStore {
    private(set) var feedings: [Feeding] = []
    private(set) var now = Date.now
    private(set) var saveFailed = false

    @ObservationIgnored private var changeTask: Task<Void, Never>?
    @ObservationIgnored private var clockTask: Task<Void, Never>?
    @ObservationIgnored private var undoEntry: (feeding: Feeding, previous: Feeding?)?

    private static let logger = Logger(subsystem: "si.wlkr.moo", category: "FeedStore")

    var last: Feeding? { feedings.first }
    var next: Side { last?.side.other ?? .left }

    init() {
        let changes = FeedingLog.changes()
        reload()
        changeTask = Task { [weak self] in
            for await _ in changes { self?.reload() }
        }
        clockTask = Task { [weak self] in
            while !Task.isCancelled {
                do {
                    try await Task.sleep(for: .seconds(30))
                } catch {
                    break
                }
                self?.now = .now
            }
        }
    }

    deinit {
        changeTask?.cancel()
        clockTask?.cancel()
    }

    func reload() {
        feedings = FeedingLog.all()
        now = .now
        Task { await FeedReminder.refresh() }
    }

    @discardableResult
    func log(_ side: Side) -> Feeding {
        let date = Date.now
        var previous: Feeding?
        defer { reload() }
        do {
            let feeding = try FeedingLog.log(side, at: date, replacing: &previous)
            undoEntry = (feeding, previous)
            return feeding
        } catch {
            recordSaveFailure(error)
            return Feeding(side: side, date: date)
        }
    }

    func undo(_ feeding: Feeding) {
        guard let undoEntry, undoEntry.feeding == feeding else { return }
        defer { reload() }
        do {
            try FeedingLog.undo(feeding, restoring: undoEntry.previous)
            self.undoEntry = nil
        } catch {
            recordSaveFailure(error)
        }
    }

    func update(_ feeding: Feeding) {
        FeedingLog.update(feeding)
        reload()
    }

    func delete(id: UUID) {
        FeedingLog.delete(id: id)
        reload()
    }

    func dismissSaveError() {
        saveFailed = false
    }

    private func recordSaveFailure(_ error: Error) {
        saveFailed = true
        Self.logger.error("Could not save the feeding log: \(error.localizedDescription, privacy: .private)")
    }
}
