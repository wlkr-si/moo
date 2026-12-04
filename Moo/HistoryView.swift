import SwiftUI

/// Every feed, grouped by day, each day opened by its Day ring. Swipe to delete, tap to edit.
struct HistoryView: View {
    @Environment(FeedStore.self) private var store
    @State private var editing: Feeding?

    var body: some View {
        VStack(spacing: 0) {
            header
            if store.feedings.isEmpty { empty } else { list }
        }
        .background(Palette.background.ignoresSafeArea())
        .mooSheet([.large])
        .sheet(item: $editing, content: EditFeedingView.init(feeding:))
    }

    private var header: some View {
        HStack {
            Text("History").styled(.largeTitle.weight(.bold), Palette.text)
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 24)
        .padding(.bottom, 4)
    }

    private var empty: some View {
        VStack(spacing: 16) {
            Spacer()
            DaisyView(size: 120, interactive: false)
            Text("Not a single moo yet.").serifItalic(.title2)
                .foregroundStyle(Palette.text)
            Spacer()
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private var list: some View {
        let calendar = Calendar.current
        let days = Dictionary(grouping: store.feedings) { calendar.startOfDay(for: $0.date) }
        return List {
            ForEach(days.keys.sorted(by: >), id: \.self) { start in
                let feedings = days[start, default: []]
                let title = dayTitle(start, calendar: calendar)
                Section {
                    ForEach(feedings) { feeding in
                        Button {
                            editing = feeding
                        } label: {
                            row(feeding)
                        }
                        .listRowBackground(Palette.card)
                    }
                    .onDelete { offsets in
                        withAnimation {
                            for index in offsets { store.edit(id: feedings[index].id, to: nil) }
                        }
                    }
                } header: {
                    HStack(spacing: 12) {
                        DayRing(feedings: feedings)
                            .frame(width: 56, height: 56)
                            .accessibilityLabel("\(title), \(feedings.count) \(feedings.count == 1 ? "feed" : "feeds")")
                        Text(title).styled(.title2.weight(.heavy), Palette.text)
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

    private func row(_ feeding: Feeding) -> some View {
        let time = MooTime.clock(feeding.date)
        return HStack(spacing: 11) {
            Image(systemName: feeding.side.circleSymbol(filled: feeding.side == .right)).font(.title3)
            Text(feeding.side.name).font(.body.weight(.semibold))
            Spacer()
            Text(time).font(.body.weight(.medium))
                .monospacedDigit()
                .foregroundStyle(Palette.quiet)
        }
        .foregroundStyle(Palette.text)
        .frame(minHeight: 40)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(feeding.side.name), \(time)")
    }

    private func dayTitle(_ start: Date, calendar: Calendar) -> String {
        if calendar.isDateInToday(start) { return "Today" }
        if calendar.isDateInYesterday(start) { return "Yesterday" }
        return start.formatted(.dateTime.weekday(.wide).month(.abbreviated).day())
    }
}
