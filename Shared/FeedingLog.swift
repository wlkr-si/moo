import Foundation
import OSLog
import WidgetKit
import notify

enum FeedingLog {
    private struct Document: Codable {
        var version = 1
        var feedings: [Feeding] = []
    }

    private enum StorageError: Error {
        case missingContainer, unsupportedVersion
    }

    private static let group = "group.si.wlkr.moo"
    private static let notification = "si.wlkr.moo.changed"
    private static let logger = Logger(subsystem: "si.wlkr.moo", category: "FeedingLog")

    static func all() -> [Feeding] {
        do {
            let url = try fileURL()
            var coordinationError: NSError?
            var result: Result<Document, Error>?
            NSFileCoordinator().coordinate(readingItemAt: url, error: &coordinationError) { coordinatedURL in
                result = Result { try read(at: coordinatedURL) }
            }
            if let coordinationError { throw coordinationError }
            return try result?.get().feedings.sorted { $0.date > $1.date } ?? []
        } catch {
            logger.error("Could not read feedings: \(error.localizedDescription, privacy: .private)")
            return []
        }
    }

    static var last: Feeding? { all().first }
    static var next: Side { last?.side.other ?? .left }
    static var count: Int { all().count }

    @discardableResult
    static func log(_ side: Side, at date: Date = .now) -> Feeding {
        var previous: Feeding?
        do {
            return try log(side, at: date, replacing: &previous)
        } catch {
            logger.error("Could not log a feeding: \(error.localizedDescription, privacy: .private)")
            return Feeding(side: side, date: date)
        }
    }

    @discardableResult
    static func log(_ side: Side, at date: Date = .now, replacing previous: inout Feeding?) throws -> Feeding {
        var feeding = Feeding(side: side, date: date)
        previous = nil
        try write { feedings in
            if let index = feedings.indices.max(by: { feedings[$0].date < feedings[$1].date }),
               abs(date.timeIntervalSince(feedings[index].date)) <= 120 {
                let last = feedings[index]
                let timestamp = last.side == side ? min(last.date, date) : date
                previous = last
                feeding = Feeding(id: last.id, side: side, date: timestamp)
                feedings[index] = feeding
            } else {
                feedings.append(feeding)
            }
            return true
        }
        return feeding
    }

    static func update(_ feeding: Feeding) {
        do {
            try write { feedings in
                guard let index = feedings.firstIndex(where: { $0.id == feeding.id }) else { return false }
                feedings[index] = feeding
                return true
            }
        } catch {
            logger.error("Could not update a feeding: \(error.localizedDescription, privacy: .private)")
        }
    }

    static func delete(id: UUID) {
        do {
            try write { feedings in
                guard let index = feedings.firstIndex(where: { $0.id == id }) else { return false }
                feedings.remove(at: index)
                return true
            }
        } catch {
            logger.error("Could not delete a feeding: \(error.localizedDescription, privacy: .private)")
        }
    }

    static func undo(_ feeding: Feeding, restoring previous: Feeding?) throws {
        try write { feedings in
            guard let index = feedings.firstIndex(of: feeding) else { return false }
            if let previous {
                feedings[index] = previous
            } else {
                feedings.remove(at: index)
            }
            return true
        }
    }

    static func changes() -> AsyncStream<Void> {
        AsyncStream(bufferingPolicy: .bufferingNewest(1)) { continuation in
            var token: Int32 = 0
            let status = notify_register_dispatch(notification, &token, .main) { _ in
                continuation.yield()
            }
            guard status == NOTIFY_STATUS_OK else {
                continuation.finish()
                return
            }
            let registeredToken = token
            continuation.onTermination = { _ in
                _ = notify_cancel(registeredToken)
            }
        }
    }

    private static func fileURL() throws -> URL {
        guard let container = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group) else {
            throw StorageError.missingContainer
        }
        return container.appendingPathComponent("feedings.json", isDirectory: false)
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

    private static func write(_ change: (inout [Feeding]) -> Bool) throws {
        let url = try fileURL()
        var coordinationError: NSError?
        var result: Result<Bool, Error>?
        NSFileCoordinator().coordinate(writingItemAt: url, options: .forReplacing, error: &coordinationError) { coordinatedURL in
            result = Result {
                var document = try read(at: coordinatedURL)
                guard change(&document.feedings) else { return false }
                let data = try JSONEncoder().encode(document)
                try data.write(to: coordinatedURL, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
                return true
            }
        }
        if let coordinationError { throw coordinationError }
        guard try result?.get() == true else { return }

        WidgetCenter.shared.reloadAllTimelines()
        ControlCenter.shared.reloadAllControls()
        _ = notify_post(notification)
    }
}
