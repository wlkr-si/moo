import SwiftUI

@main
@MainActor
struct MooApp: App {
    @State private var store = FeedStore()
    @State private var bell = DinnerBell()
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(Appearance.storageKey) private var appearance = Appearance.system.rawValue

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environment(store)
                .environment(bell)
                .fontDesign(.rounded)
                .preferredColorScheme(Appearance(rawValue: appearance)?.scheme)
                .task { await OldReminderCleanup.runOnce() }
                .task { await bell.observeAuthorization() }
                .onChange(of: scenePhase, initial: true) { _, phase in
                    guard phase == .active else { return }
                    store.reload()
                    Task { await bell.refresh() }
                }
        }
    }
}
