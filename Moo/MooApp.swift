import SwiftUI

@main
@MainActor
struct MooApp: App {
    @State private var store = FeedStore()
    @State private var bell = DinnerBell()
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(Appearance.storageKey) private var appearance = Appearance.system.rawValue
    /// Auto turns dark at 9 PM and light at 7 AM, so the clock keeps ticking while Moo is open.
    @State private var clock = Date.now

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environment(store)
                .environment(bell)
                .fontDesign(.rounded)
                .preferredColorScheme(Appearance(rawValue: appearance)?.scheme(at: clock))
                .task { await tick() }
                .task { await OldReminderCleanup.runOnce() }
                .task { await bell.observeAuthorization() }
                .onChange(of: scenePhase, initial: true) { _, phase in
                    guard phase == .active else { return }
                    clock = .now
                    store.reload()
                    Task { await bell.refresh() }
                }
        }
    }

    private func tick() async {
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(60))
            clock = .now
        }
    }
}
