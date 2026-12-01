import SwiftUI
import UserNotifications

@main
@MainActor
struct MooApp: App {
    @State private var store = FeedStore()
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(Appearance.storageKey) private var appearance = Appearance.system.rawValue

    init() {
        Notifier.installSounds()
        UNUserNotificationCenter.current().delegate = NotificationPresenter.shared
    }

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environment(store)
                .fontDesign(.rounded)
                .preferredColorScheme(Appearance(rawValue: appearance)?.scheme)
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active { store.reload() }
                }
        }
    }
}
