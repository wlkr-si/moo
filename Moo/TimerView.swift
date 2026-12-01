import SwiftUI
import UIKit

/// Everything about time. Today: the next-feed reminder. Later sections: a feeding timer and countdowns,
/// built on the same Notifier and TimerSettings.
struct TimerView: View {
    @Environment(FeedStore.self) private var store
    @AppStorage(TimerSettings.Key.reminderEnabled, store: TimerSettings.store) private var enabled = false
    @AppStorage(TimerSettings.Key.reminderMinutes, store: TimerSettings.store) private var minutes = 180
    @AppStorage(TimerSettings.Key.reminderSound, store: TimerSettings.store) private var sound = ReminderSound.moo.rawValue
    @State private var denied = false
    @State private var tries = 0

    private var settings: TimerSettings {
        TimerSettings(reminderEnabled: enabled, reminderMinutes: minutes, reminderSound: ReminderSound(rawValue: sound) ?? .moo)
    }

    private var status: String? {
        guard enabled else { return nil }
        if let date = FeedReminder.fireDate(after: store.last, settings: settings, now: store.now) {
            return "Next nudge at \(MooTime.clock(date))"
        }
        return "After your next feed"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Timer")
                    .font(.title2.weight(.heavy))
                    .padding(.top, 26)
                reminder
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 24)
        }
        .foregroundStyle(Palette.text)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Palette.background)
        .sensoryFeedback(.success, trigger: tries)
        .task { denied = await Notifier.isDenied() }
        .onChange(of: enabled) { _, on in
            Task {
                if on, !(await Notifier.isAllowed()), !(await Notifier.requestPermission()) {
                    enabled = false
                    denied = true
                }
                await FeedReminder.refresh()
            }
        }
        .onChange(of: minutes) { _, _ in Task { await FeedReminder.refresh() } }
        .onChange(of: sound) { _, _ in Task { await FeedReminder.refresh() } }
    }

    private var reminder: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image("Daisy")
                    .resizable()
                    .frame(width: 46, height: 46)
                    .background(Palette.halo, in: .circle)
                    .accessibilityHidden(true)
                Toggle(isOn: $enabled) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Next-feed reminder")
                            .font(.body.weight(.semibold))
                        if let status {
                            Text(status)
                                .font(.subheadline)
                                .foregroundStyle(Palette.quiet)
                                .contentTransition(.numericText())
                        }
                    }
                }
                .tint(Palette.selected)
            }
            if enabled {
                field("After") {
                    Picker("After", selection: $minutes) {
                        ForEach(TimerSettings.reminderChoices, id: \.self) { choice in
                            Text(MooTime.intervalShort(minutes: choice)).tag(choice)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                field("Sound") {
                    Picker("Sound", selection: $sound) {
                        ForEach(ReminderSound.allCases) { choice in
                            Text(choice.name).tag(choice.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                Button {
                    tries += 1
                    Task { await FeedReminder.sendTest() }
                } label: {
                    Label("Try it", systemImage: "bell.badge.fill")
                        .font(.subheadline.weight(.bold))
                        .padding(.horizontal, 16)
                        .frame(height: 40)
                        .background(Palette.tilePeach, in: .capsule)
                }
                .buttonStyle(.plain)
            }
            if denied {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Notifications are off for Moo.")
                        .font(.subheadline)
                        .foregroundStyle(Palette.quiet)
                    Button("Open Settings") {
                        if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    }
                    .font(.subheadline.weight(.bold))
                    .tint(Palette.text)
                }
            }
        }
        .padding(16)
        .background(Palette.card, in: .rect(cornerRadius: 22, style: .continuous))
        .animation(.snappy, value: enabled)
    }

    private func field<Content: View>(_ title: String, @ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Palette.quiet)
            content()
        }
    }
}
