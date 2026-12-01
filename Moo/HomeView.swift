import SwiftUI

/// The one screen: Daisy, how long since the last feed, and the two big buttons.
struct HomeView: View {
    @Environment(FeedStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @ScaledMetric(relativeTo: .largeTitle) private var heroSize: CGFloat = 72

    @State private var menuOpen = false
    @State private var destination: MenuDestination?
    @State private var nightLight = false
    @State private var undoFeeding: Feeding?
    @State private var undoTask: Task<Void, Never>?
    @State private var logCount = 0
    @State private var undoCount = 0
    @State private var milestone: Milestone?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                DaisyView()
                    .padding(.top, 4)
                hero
                    .padding(.top, 18)
                Spacer(minLength: 12)
                undo
                SideButtons(selected: store.last?.side, onLog: log)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Palette.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        withAnimation(.snappy(duration: 0.3)) { menuOpen = true }
                    } label: {
                        Image(systemName: "square.grid.2x2")
                    }
                    .accessibilityLabel("Menu")
                }
            }
            .tint(Palette.text)
        }
        .overlay {
            if menuOpen {
                MenuView(
                    close: { withAnimation(.snappy(duration: 0.25)) { menuOpen = false } },
                    open: { destination = $0 },
                    nightLight: { withAnimation(.easeInOut(duration: 0.6)) { nightLight = true } }
                )
                .transition(
                    reduceMotion
                        ? .opacity
                        : .asymmetric(
                            insertion: .scale(scale: 0.94, anchor: .topTrailing).combined(with: .opacity),
                            removal: .scale(scale: 0.97, anchor: .topTrailing).combined(with: .opacity)
                        )
                )
            }
        }
        .overlay {
            if nightLight {
                NightLightView(last: store.last, now: store.now) {
                    withAnimation(.easeInOut(duration: 0.6)) { nightLight = false }
                }
                .transition(.opacity)
                .zIndex(1)
            }
        }
        .statusBarHidden(nightLight)
        .persistentSystemOverlays(nightLight ? .hidden : .automatic)
        .sheet(item: $destination) { destination in
            switch destination {
            case .history: HistoryView()
            case .appIcon: IconPicker()
            case .timer: TimerView()
            case .lockScreen: LockScreenHelpView()
            case .settings: SettingsView()
            case .about: AboutView()
            }
        }
        .sheet(item: $milestone) { milestone in
            MilestoneView(milestone: milestone)
        }
        .alert("That feed didn't save. Try again.", isPresented: Binding(get: { store.saveFailed }, set: { if !$0 { store.dismissSaveError() } })) {
            Button("OK", role: .cancel) {}
        }
        .sensoryFeedback(.success, trigger: logCount)
        .sensoryFeedback(.impact(flexibility: .soft), trigger: undoCount)
        .onAppear(perform: checkMilestone)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { checkMilestone() }
        }
    }

    // MARK: Hero

    @ViewBuilder private var hero: some View {
        if let last = store.last {
            let hero = MooTime.hero(since: last.date, now: store.now)
            VStack(spacing: 14) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(hero.value)
                        .font(.system(size: heroSize, weight: .heavy, design: .rounded))
                        .monospacedDigit()
                        .contentTransition(.numericText())
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    if hero.showsAgo {
                        Text("ago")
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(Palette.quiet)
                            .transition(.opacity)
                    }
                }
                .foregroundStyle(Palette.text)
                .animation(.snappy, value: hero.value)

                Text(MooTime.lastLine(last))
                    .font(.title3.weight(.medium))
                    .foregroundStyle(Palette.quiet)
                    .contentTransition(.numericText())
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(MooTime.spoken(since: last.date, now: store.now)) since the last feed, \(last.side.name.lowercased()) side")
        } else {
            Text("The milk bar is open.")
                .font(.title)
                .fontDesign(.serif)
                .italic()
                .foregroundStyle(Palette.text)
                .multilineTextAlignment(.center)
        }
    }

    // MARK: Undo

    private var undo: some View {
        ZStack {
            if let feeding = undoFeeding {
                Button {
                    undoCount += 1
                    undoTask?.cancel()
                    withAnimation(.snappy) {
                        store.undo(feeding)
                        undoFeeding = nil
                    }
                } label: {
                    Label("Undo", systemImage: "arrow.uturn.backward")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Palette.text)
                        .padding(.horizontal, 20)
                        .frame(height: 46)
                }
                .buttonStyle(.plain)
                .glassEffect(.regular.interactive(), in: .capsule)
                .transition(.opacity.combined(with: .scale(scale: 0.9)))
            }
        }
        .frame(height: 46)
        .padding(.bottom, 20)
    }

    // MARK: Actions

    private func log(_ side: Side) {
        let feeding = withAnimation(.snappy) { store.log(side) }
        logCount += 1
        withAnimation(.snappy) { undoFeeding = feeding }
        undoTask?.cancel()
        undoTask = Task {
            try? await Task.sleep(for: .seconds(5))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.3)) { undoFeeding = nil }
        }
        checkMilestone()
    }

    private func checkMilestone() {
        guard milestone == nil, let due = Milestone.due(count: store.feedings.count) else { return }
        Milestone.markShown(due)
        milestone = due
    }

}

#Preview {
    HomeView()
        .environment(FeedStore())
        .fontDesign(.rounded)
}
