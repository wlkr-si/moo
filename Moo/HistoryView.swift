import SwiftUI

/// Every feed, grouped by day, each day opened by its Day ring. Swipe to delete, tap to edit.
struct HistoryView: View {
    @Environment(FeedStore.self) private var store
    @State private var editing: Feeding?
    @State private var showIcons = false

    var body: some View {
        VStack(spacing: 0) {
            header
            if store.feedings.isEmpty {
                empty
            } else {
                list
            }
        }
        .background(Palette.background.ignoresSafeArea())
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Palette.background)
        .sheet(item: $editing) { feeding in
            EditFeedingView(feeding: feeding)
        }
        .sheet(isPresented: $showIcons) {
            IconPicker()
        }
    }

    private var header: some View {
        HStack {
            Text("History")
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(Palette.text)
            Spacer()
            Menu {
                Button {
                    showIcons = true
                } label: {
                    Label("App Icon", systemImage: "app.badge")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Palette.text)
                    .frame(width: 44, height: 44)
                    .glassEffect(.regular.interactive(), in: .circle)
            }
            .accessibilityLabel("More")
        }
        .padding(.horizontal, 20)
        .padding(.top, 24)
        .padding(.bottom, 4)
    }

    private var empty: some View {
        VStack(spacing: 16) {
            Spacer()
            DaisyView(size: 120, interactive: false)
            Text("Not a single moo yet.")
                .font(.title2)
                .fontDesign(.serif)
                .italic()
                .foregroundStyle(Palette.text)
            Spacer()
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private var list: some View {
        List {
            ForEach(HistoryDay.group(store.feedings)) { day in
                Section {
                    ForEach(day.feedings) { feeding in
                        Button {
                            editing = feeding
                        } label: {
                            HistoryRow(feeding: feeding)
                        }
                        .listRowBackground(Palette.card)
                    }
                    .onDelete { offsets in
                        withAnimation {
                            for index in offsets { store.delete(id: day.feedings[index].id) }
                        }
                    }
                } header: {
                    HStack(spacing: 12) {
                        DayRing(feedings: day.feedings)
                            .frame(width: 56, height: 56)
                            .accessibilityLabel("\(day.title), \(day.feedings.count) \(day.feedings.count == 1 ? "feed" : "feeds")")
                        Text(day.title)
                            .font(.title2.weight(.heavy))
                            .foregroundStyle(Palette.text)
                            .accessibilityHidden(true)
                    }
                    .textCase(nil)
                    .padding(.leading, -16)
                    .padding(.bottom, 4)
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .listRowSeparatorTint(Palette.hairline)
        .listSectionSpacing(18)
    }
}

private struct HistoryRow: View {
    let feeding: Feeding

    var body: some View {
        HStack(spacing: 11) {
            Image(systemName: feeding.side == .left ? "l.circle" : "r.circle.fill")
                .font(.title3)
            Text(feeding.side.name)
                .font(.body.weight(.semibold))
            Spacer()
            Text(MooTime.clock(feeding.date))
                .font(.body.weight(.medium))
                .monospacedDigit()
                .foregroundStyle(Palette.quiet)
        }
        .foregroundStyle(Palette.text)
        .frame(minHeight: 40)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(feeding.side.name), \(MooTime.clock(feeding.date))")
    }
}

struct HistoryDay: Identifiable {
    let start: Date
    let feedings: [Feeding]
    var id: Date { start }

    var title: String {
        let calendar = Calendar.current
        if calendar.isDateInToday(start) { return "Today" }
        if calendar.isDateInYesterday(start) { return "Yesterday" }
        return start.formatted(.dateTime.weekday(.wide).month(.abbreviated).day())
    }

    static func group(_ feedings: [Feeding]) -> [HistoryDay] {
        let calendar = Calendar.current
        let byDay = Dictionary(grouping: feedings) { calendar.startOfDay(for: $0.date) }
        return byDay
            .map { HistoryDay(start: $0.key, feedings: $0.value.sorted { $0.date > $1.date }) }
            .sorted { $0.start > $1.start }
    }
}
