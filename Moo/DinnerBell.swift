import AlarmKit
import Foundation
import Observation
import OSLog
import SwiftUI

/// Owns the saved feed times and keeps their system alarms in sync.
@MainActor
@Observable
final class DinnerBell {
    enum Permission: Sendable { case notAsked, allowed, denied }

    private(set) var bells: [Bell]
    private(set) var isOn: Bool
    /// Off means a bell only vibrates.
    private(set) var sound: Bool
    private(set) var permission = Permission.notAsked
    private(set) var tooMany = false

    private static let timesKey = "bell.times"
    private static let mainSwitchKey = "bell.on"
    private static let recentKey = "bell.recent"
    private static let soundKey = "bell.sound"
    private static let scheduledAsKey = "bell.scheduledAs"
    private static let previewID = UUID(uuid: (
        0xD1, 0xBB, 0x80, 0xE0, 0xE9, 0x98, 0x49, 0xDF, 0xBD, 0x1B, 0xDA, 0xFA, 0xA5, 0x56, 0xE5, 0xE4
    ))
    private static let weekdays: [Locale.Weekday] = [
        .sunday, .monday, .tuesday, .wednesday, .thursday, .friday, .saturday
    ]

    private let defaults = UserDefaults.standard
    private let logger = Logger(subsystem: "si.wlkr.moo", category: "DinnerBell")

    @ObservationIgnored private var recentIDs: [Bell.ID]
    @ObservationIgnored private var syncTask: Task<Void, Never>?
    @ObservationIgnored private var needsSync = false
    @ObservationIgnored private var needsPermission = false
    @ObservationIgnored private var needsPreview = false

    init() {
        let defaults = UserDefaults.standard
        var saved: [Bell] = []
        if let data = defaults.data(forKey: Self.timesKey) {
            do {
                saved = try JSONDecoder().decode([Bell].self, from: data)
            } catch {
                logger.error("Could not read saved Dinner bell times: \(error)")
            }
        }
        bells = saved.sorted { $0.minuteOfDay < $1.minuteOfDay }
        isOn = defaults.object(forKey: Self.mainSwitchKey) as? Bool ?? true
        sound = defaults.object(forKey: Self.soundKey) as? Bool ?? true
        recentIDs = (defaults.stringArray(forKey: Self.recentKey) ?? []).compactMap(UUID.init(uuidString:))
        updatePermission()
    }

    /// The next enabled daily bell on this phone.
    func nextRing(after now: Date) -> Date? {
        guard isOn, permission == .allowed else { return nil }
        return bells.filter(\.isOn).compactMap { $0.nextRing(after: now) }.min()
    }

    /// Starts three hours after the last time added or edited.
    func suggestedTime(now: Date = .now) -> (hour: Int, minute: Int) {
        if let latest = recentIDs.lazy.compactMap({ id in self.bells.first { $0.id == id } }).first ?? bells.last {
            return ((latest.hour + 3) % 24, latest.minute)
        }

        let calendar = Calendar.current
        let minute = calendar.component(.minute, from: now)
        let minuteStart = calendar.dateInterval(of: .minute, for: now)?.start ?? now
        let next = calendar.date(byAdding: .minute, value: 30 - minute % 30, to: minuteStart) ?? now
        return (calendar.component(.hour, from: next), calendar.component(.minute, from: next))
    }

    func add(hour: Int, minute: Int) async {
        guard (0..<24).contains(hour), (0..<60).contains(minute) else { return }
        let id: Bell.ID
        if bells.isEmpty, !isOn {
            // The main switch hides while the list is empty, so a first time must not land silenced.
            isOn = true
            defaults.set(true, forKey: Self.mainSwitchKey)
        }
        if let index = bells.firstIndex(where: { $0.hour == hour && $0.minute == minute }) {
            bells[index].isOn = true
            id = bells[index].id
        } else {
            let bell = Bell(hour: hour, minute: minute)
            bells.append(bell)
            id = bell.id
        }
        saveBells(touched: id)
        await sync(requestPermission: true)
    }

    func change(_ id: Bell.ID, hour: Int, minute: Int) async {
        guard (0..<24).contains(hour), (0..<60).contains(minute),
              let index = bells.firstIndex(where: { $0.id == id }) else { return }

        var touched = id
        if let match = bells.firstIndex(where: { $0.id != id && $0.hour == hour && $0.minute == minute }) {
            // Keep the alarm already at this time, including a ring in progress.
            bells[match].isOn = bells[match].isOn || bells[index].isOn
            touched = bells[match].id
            bells.remove(at: index)
        } else {
            bells[index].hour = hour
            bells[index].minute = minute
        }
        saveBells(touched: touched)
        await sync()
    }

    func delete(_ id: Bell.ID) async {
        bells.removeAll { $0.id == id }
        saveBells()
        await sync()
    }

    func setOn(_ id: Bell.ID, _ on: Bool) async {
        guard let index = bells.firstIndex(where: { $0.id == id }) else { return }
        bells[index].isOn = on
        saveBells()
        await sync(requestPermission: on)
    }

    func setMainSwitch(_ on: Bool) async {
        isOn = on
        defaults.set(on, forKey: Self.mainSwitchKey)
        await sync(requestPermission: on)
    }

    /// Rings or only vibrates, for every bell. A silent phone still rings while this is on.
    func setSound(_ on: Bool) async {
        sound = on
        defaults.set(on, forKey: Self.soundKey)
        await sync()
    }

    /// Schedules a sample with the same system alert and sound as a daily bell.
    func tryIt() async {
        await sync(requestPermission: true, preview: true)
    }

    /// Re-reads system permission and repairs any missing schedules. Asks for permission if she has bells
    /// that should ring but was never asked (say the app closed while the prompt was up).
    func refresh() async {
        await sync(requestPermission: isOn && bells.contains(where: \.isOn))
    }

    /// Reconciles immediately when system alarm permission changes.
    func observeAuthorization() async {
        for await _ in AlarmManager.shared.authorizationUpdates {
            guard !Task.isCancelled else { return }
            await refresh()
        }
    }

    private func saveBells(touched id: Bell.ID? = nil) {
        bells.sort { $0.minuteOfDay < $1.minuteOfDay }
        let savedIDs = Set(bells.map(\.id))
        recentIDs.removeAll { $0 == id || !savedIDs.contains($0) }
        if let id { recentIDs.insert(id, at: 0) }

        do {
            defaults.set(try JSONEncoder().encode(bells), forKey: Self.timesKey)
            defaults.set(recentIDs.map(\.uuidString), forKey: Self.recentKey)
        } catch {
            logger.error("Could not save Dinner bell times: \(error)")
        }
    }

    private func updatePermission(_ state: AlarmManager.AuthorizationState = AlarmManager.shared.authorizationState) {
        switch state {
        case .notDetermined: permission = .notAsked
        case .authorized: permission = .allowed
        case .denied: permission = .denied
        @unknown default: permission = .denied
        }
    }

    // Serialize AlarmKit writes. Edits made while a write is in flight request another pass.
    private func sync(requestPermission: Bool = false, preview: Bool = false) async {
        needsSync = true
        needsPermission = needsPermission || requestPermission
        needsPreview = needsPreview || preview

        if syncTask == nil {
            syncTask = Task {
                while needsSync {
                    needsSync = false
                    let request = needsPermission
                    needsPermission = false
                    updatePermission()
                    if request && permission == .notAsked {
                        do {
                            updatePermission(try await AlarmManager.shared.requestAuthorization())
                        } catch {
                            logger.error("Could not request Dinner bell permission: \(error)")
                            updatePermission()
                        }
                    }

                    let preview = needsPreview
                    needsPreview = false
                    if permission == .allowed {
                        await syncAlarms(preview: preview)
                    } else {
                        tooMany = false
                    }
                }
                syncTask = nil
            }
        }
        await syncTask?.value
    }

    private func syncAlarms(preview: Bool) async {
        let alarms: [Alarm]
        do {
            alarms = try AlarmManager.shared.alarms
        } catch {
            logger.error("Could not read Dinner bell alarms: \(error)")
            return
        }

        let enabled = isOn ? bells.filter(\.isOn) : []
        // An alarm keeps the sound and buttons it was scheduled with, so a new style replaces them all.
        let style = sound ? "ring" : "vibrate"
        let restyle = defaults.string(forKey: Self.scheduledAsKey) != style
        let schedules = Dictionary(uniqueKeysWithValues: enabled.map { bell in
            (bell.id, Alarm.Schedule.Relative(
                time: .init(hour: bell.hour, minute: bell.minute),
                repeats: .weekly(Self.weekdays)
            ))
        })
        var existing = Set<Alarm.ID>()
        var succeeded = true

        // Cancel removed and changed alarms before scheduling, so they free their slots.
        for alarm in alarms where alarm.id != Self.previewID {
            if !restyle,
               let expected = schedules[alarm.id],
               case .relative(let actual) = alarm.schedule,
               actual.time == expected.time,
               case .weekly(let weekdays) = actual.repeats,
               Set(weekdays) == Set(Self.weekdays) {
                existing.insert(alarm.id)
            } else if !cancel(alarm.id) {
                existing.insert(alarm.id)
                succeeded = false
            }
        }

        for bell in enabled where !existing.contains(bell.id) {
            if needsSync {
                needsPreview = needsPreview || preview
                return
            }
            if let schedule = schedules[bell.id], !(await scheduleAlarm(bell.id, at: .relative(schedule), sound: sound)) {
                succeeded = false
            }
        }

        if preview {
            let alreadyScheduled = alarms.contains { $0.id == Self.previewID }
            if !alreadyScheduled || cancel(Self.previewID) {
                let date = Date.now.addingTimeInterval(5)
                if !(await scheduleAlarm(Self.previewID, at: .fixed(date), sound: sound)) {
                    succeeded = false
                }
            } else {
                succeeded = false
            }
        }

        if succeeded {
            tooMany = false
            if !needsSync { defaults.set(style, forKey: Self.scheduledAsKey) }
        }
    }

    private func cancel(_ id: Alarm.ID) -> Bool {
        do {
            try AlarmManager.shared.cancel(id: id)
            return true
        } catch {
            logger.error("Could not cancel Dinner bell: \(error)")
            return false
        }
    }

    /// The system vibrates with every alarm, so a bell that only vibrates is one with a silent sound.
    private func scheduleAlarm(_ id: Alarm.ID, at schedule: Alarm.Schedule, sound: Bool) async -> Bool {
        let configuration = AlarmManager.AlarmConfiguration(
            schedule: schedule,
            attributes: AlarmAttributes(
                presentation: AlarmPresentation(alert: .init(title: "Time to feed")),
                metadata: BellMetadata(),
                tintColor: Color(red: 214.0 / 255, green: 166.0 / 255, blue: 81.0 / 255)
            ),
            sound: .named(sound ? "dinner-bell.caf" : "dinner-bell-quiet.caf")
        )
        do {
            _ = try await AlarmManager.shared.schedule(id: id, configuration: configuration)
            return true
        } catch AlarmManager.AlarmError.maximumLimitReached {
            tooMany = true
        } catch {
            logger.error("Could not schedule Dinner bell: \(error)")
        }
        return false
    }
}
