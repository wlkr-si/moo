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
    @State private var undoLog: (() -> Void)?
    @State private var undoTask: Task<Void, Never>?
    @State private var logCount = 0
    @State private var undoCount = 0
    @State private var milestone: Milestone?

    var body: some View {
        @Bindable var store = store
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
                    nightLight: { showNightLight(true) }
                )
                .transition(
                    reduceMotion
                        ? .opacity
                        : .asymmetric(insertion: menuTransition(0.94), removal: menuTransition(0.97))
                )
            }
        }
        .overlay {
            if nightLight {
                NightLightView(last: store.last, now: store.now) {
                    showNightLight(false)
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
            case .dinnerBell: DinnerBellView()
            case .lockScreen: LockScreenHelpView()
            case .settings: SettingsView()
            case .about: AboutView()
            }
        }
        .sheet(item: $milestone, content: MilestoneView.init(milestone:))
        .alert("That feed didn't save. Try again.", isPresented: $store.saveFailed) {
            Button("OK", role: .cancel) {}
        }
        .sensoryFeedback(.success, trigger: logCount)
        .sensoryFeedback(.impact(flexibility: .soft), trigger: undoCount)
        .onAppear(perform: checkMilestone)
        .onChange(of: scenePhase) { if scenePhase == .active { checkMilestone() } }
    }

    private func menuTransition(_ scale: CGFloat) -> AnyTransition {
        .scale(scale: scale, anchor: .topTrailing).combined(with: .opacity)
    }

    private func showNightLight(_ visible: Bool) {
        withAnimation(.easeInOut(duration: 0.6)) { nightLight = visible }
    }

    @ViewBuilder private var hero: some View {
        if let last = store.last {
            let hero = MooTime.hero(since: last.date, now: store.now)
            VStack(spacing: 14) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(hero.value).font(.system(size: heroSize, weight: .heavy, design: .rounded))
                        .monospacedDigit()
                        .contentTransition(.numericText())
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    if hero.showsAgo {
                        Text("ago").styled(.title2.weight(.semibold), Palette.quiet)
                            .transition(.opacity)
                    }
                }
                .foregroundStyle(Palette.text)
                .animation(.snappy, value: hero.value)

                Text(MooTime.lastLine(last)).styled(.title3.weight(.medium), Palette.quiet)
                    .contentTransition(.numericText())
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(MooTime.spoken(since: last.date, now: store.now)) since the last feed, \(last.side.name.lowercased()) side")
        } else {
            Text("The milk bar is open.").serifItalic(.title)
                .foregroundStyle(Palette.text)
                .multilineTextAlignment(.center)
        }
    }

    private var undo: some View {
        ZStack {
            if undoLog != nil {
                Button {
                    undoCount += 1
                    undoTask?.cancel()
                    withAnimation(.snappy) {
                        undoLog?()
                        undoLog = nil
                    }
                } label: {
                    Label("Undo", systemImage: "arrow.uturn.backward").font(.body.weight(.semibold))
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

    private func log(_ side: Side) {
        let undoLog = withAnimation(.snappy) { store.log(side) }
        logCount += 1
        withAnimation(.snappy) { self.undoLog = undoLog }
        undoTask?.cancel()
        undoTask = Task {
            guard (try? await Task.sleep(for: .seconds(5))) != nil, !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.3)) { self.undoLog = nil }
        }
        checkMilestone()
    }

    private func checkMilestone() {
        if milestone == nil { milestone = Milestone.takeDue(count: store.feedings.count) }
    }
}

#Preview {
    HomeView()
        .environment(FeedStore())
        .environment(DinnerBell())
        .fontDesign(.rounded)
}

func sheetTitle(_ title: LocalizedStringKey) -> Text {
    Text(title).font(.title2.weight(.heavy))
}

extension View {
    func mooSheet(_ detents: Set<PresentationDetent> = [.medium]) -> some View {
        presentationDetents(detents)
            .presentationDragIndicator(.visible)
            .presentationBackground(Palette.background)
    }
}
