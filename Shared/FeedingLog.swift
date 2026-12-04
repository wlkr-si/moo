import Foundation
import OSLog
import WidgetKit
import notify

enum FeedingLog {
    private struct Document: Codable {
        var version = 1
        var feedings: [Feeding] = []
    }

    private enum StorageError: Error { case missingContainer, unsupportedVersion }
    private static let notification = "si.wlkr.moo.changed"
    private static let logger = Logger(subsystem: "si.wlkr.moo", category: "FeedingLog")

    static func all() -> [Feeding] { readFeedings().sorted { $0.date > $1.date } }
    static var last: Feeding? { readFeedings().max { $0.date < $1.date } }

    static func log(_ side: Side, at date: Date = .now) throws -> (feeding: Feeding, replaced: Feeding?) {
        var feeding = Feeding(side: side, date: date)
        var replaced: Feeding?
        try write { feedings in
            if let index = feedings.indices.max(by: { feedings[$0].date < feedings[$1].date }),
               abs(date.timeIntervalSince(feedings[index].date)) <= 120 {
                let last = feedings[index]
                replaced = last
                feeding = Feeding(id: last.id, side: side, date: last.side == side ? min(last.date, date) : date)
                feedings[index] = feeding
            } else {
                feedings.append(feeding)
            }
            return true
        }
        return (feeding, replaced)
    }

    /// Replaces the feeding with this id, or deletes it when `replacement` is nil.
    static func edit(id: UUID, to replacement: Feeding?) {
        do {
            try replace(matching: { $0.id == id }, with: replacement)
        } catch {
            let action = replacement == nil ? "delete" : "update"
            logger.error("Could not \(action, privacy: .public) a feeding: \(error.localizedDescription, privacy: .private)")
        }
    }

    static func undo(_ feeding: Feeding, restoring previous: Feeding?) throws {
        try replace(matching: { $0 == feeding }, with: previous)
    }

    private static func replace(matching: (Feeding) -> Bool, with feeding: Feeding?) throws {
        try write { feedings in
            guard let index = feedings.firstIndex(where: matching) else { return false }
            if let feeding {
                feedings[index] = feeding
            } else {
                feedings.remove(at: index)
            }
            return true
        }
    }

    static func changes() -> AsyncStream<Void> {
        AsyncStream(bufferingPolicy: .bufferingNewest(1)) { continuation in
            var token: Int32 = 0
            let status = notify_register_dispatch(notification, &token, .main) { _ in continuation.yield() }
            if status == NOTIFY_STATUS_OK {
                continuation.onTermination = { [token] _ in _ = notify_cancel(token) }
            } else {
                continuation.finish()
            }
        }
    }

    private static func readFeedings() -> [Feeding] {
        do {
            return try coordinate { try read(at: $0).feedings } ?? []
        } catch {
            logger.error("Could not read feedings: \(error.localizedDescription, privacy: .private)")
            return []
        }
    }

    private static func read(at url: URL) throws -> Document {
        do {
            let document = try JSONDecoder().decode(Document.self, from: Data(contentsOf: url))
            guard document.version == 1 else { throw StorageError.unsupportedVersion }
            return document
        } catch let error as CocoaError where error.code == .fileReadNoSuchFile {
            return Document()
        }
    }

    private static func coordinate<Value>(writing: Bool = false, _ access: (URL) throws -> Value) throws -> Value? {
        guard let container = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.si.wlkr.moo") else {
            throw StorageError.missingContainer
        }
        let url = container.appendingPathComponent("feedings.json", isDirectory: false)
        let coordinator = NSFileCoordinator()
        var error: NSError?
        var result: Result<Value, Error>?
        if writing {
            coordinator.coordinate(writingItemAt: url, options: .forReplacing, error: &error) { coordinatedURL in
                result = Result { try access(coordinatedURL) }
            }
        } else {
            coordinator.coordinate(readingItemAt: url, error: &error) { coordinatedURL in
                result = Result { try access(coordinatedURL) }
            }
        }
        if let error { throw error }
        return try result?.get()
    }

    private static func write(_ change: (inout [Feeding]) -> Bool) throws {
        let wrote = try coordinate(writing: true) { url in
            var document = try read(at: url)
            guard change(&document.feedings) else { return false }
            try JSONEncoder().encode(document).write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
            return true
        }
        guard wrote == true else { return }
        WidgetCenter.shared.reloadAllTimelines()
        ControlCenter.shared.reloadAllControls()
        _ = notify_post(notification)
    }
}
