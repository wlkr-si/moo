import SwiftUI
import UIKit

/// The Dinner bell: her feed times, like the Clock app's alarms. Each time has its own switch and the
/// title's switch silences them all. Tap a time to change it, swipe to delete. Under the times she picks
/// Sound or Vibrate for every bell. Only reads DinnerBell.
struct DinnerBellView: View {
    @Environment(DinnerBell.self) private var bell
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var editing: BellTimeSheet.Purpose?
    @State private var tries = 0

    var body: some View {
        VStack(spacing: 0) {
            header
            if bell.permission == .denied { denied }
            if bell.bells.isEmpty { empty } else { list }
        }
        .foregroundStyle(Palette.text)
        .background(Palette.background.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) { actions }
        .mooSheet(typeSize.isAccessibilitySize ? [.large] : [.medium, .large])
        .sheet(item: $editing, content: BellTimeSheet.init)
        .sensoryFeedback(.success, trigger: tries)
        .animation(.snappy, value: bell.bells)
        .animation(.snappy, value: bell.isOn)
    }

    private var header: some View {
        HStack {
            Text("Dinner bell").font(.largeTitle.weight(.bold))
            Spacer()
            if !bell.bells.isEmpty {
                Toggle("Dinner bell", isOn: Binding(get: { bell.isOn }, set: { on in Task { await bell.setMainSwitch(on) } }))
                    .labelsHidden()
                    .tint(Palette.selected)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 24)
        .padding(.bottom, 4)
    }

    private var denied: some View {
        HStack {
            Text("Alarms are off for Moo.").styled(.subheadline.weight(.semibold), Palette.quiet)
            Spacer()
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .font(.subheadline.weight(.bold))
            .tint(Palette.text)
        }
        .padding(16)
        .background(Palette.card, in: .rect(cornerRadius: 20, style: .continuous))
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }

    private var empty: some View {
        VStack(spacing: 14) {
            Spacer()
            DaisyView(size: 110, interactive: false)
            Text("All quiet in the barn.").serifItalic(.title2)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private var list: some View {
        List {
            Section {
                ForEach(bell.bells) { item in
                    row(item).listRowBackground(Palette.card)
                }
                .onDelete { offsets in
                    let ids = offsets.map { bell.bells[$0].id }
                    Task { for id in ids { await bell.delete(id) } }
                }
            } footer: {
                if bell.tooMany {
                    Text("This iPhone holds too many alarms.").styled(.footnote.weight(.semibold), Palette.quiet)
                }
            }
            Section {
                segmentedPicker(
                    "Alert",
                    selection: Binding(get: { bell.sound }, set: { on in Task { await bell.setSound(on) } }),
                    options: [true, false], id: \.self
                ) {
                    Text($0 ? "Sound" : "Vibrate").tag($0)
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }
        }
        .listStyle(.insetGrouped)
        .listSectionSpacing(14)
        .scrollContentBackground(.hidden)
        .listRowSeparatorTint(Palette.hairline)
        .contentMargins(.top, 12, for: .scrollContent)
    }

    private func row(_ item: Bell) -> some View {
        let isOn = Binding(get: { item.isOn }, set: { on in Task { await bell.setOn(item.id, on) } })
        let rings = item.isOn && bell.isOn
        let time = MooTime.clock(item.date())
        return HStack(spacing: 12) {
            Button { editing = .change(item) } label: {
                BellClock(hour: item.hour, minute: item.minute, color: rings ? Palette.text : Palette.quiet)
                    .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            Toggle(time, isOn: isOn)
                .labelsHidden()
                .tint(bell.isOn ? Palette.selected : Palette.quiet)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityRepresentation { Toggle(time, isOn: isOn) }
        .accessibilityAction(named: "Change time") { editing = .change(item) }
    }

    private var actions: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
        return layout {
            Button {
                let start = bell.suggestedTime()
                editing = .add(hour: start.hour, minute: start.minute)
            } label: {
                capsule("Add a time", symbol: "plus", fill: Palette.selected, text: Palette.onSelected)
            }
            Button {
                tries += 1
                Task { await bell.tryIt() }
            } label: {
                capsule("Try it", symbol: "bell.fill", fill: Palette.tilePeach, text: Palette.text)
            }
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 6)
        .background(Palette.background)
        .background(alignment: .top) {
            LinearGradient(colors: [Palette.background.opacity(0), Palette.background], startPoint: .top, endPoint: .bottom)
                .frame(height: 20)
                .offset(y: -20)
                .allowsHitTesting(false)
        }
    }

    private func capsule(_ title: LocalizedStringKey, symbol: String, fill: Color, text: Color) -> some View {
        Label(title, systemImage: symbol)
            .font(.headline.weight(.heavy))
            .foregroundStyle(text)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(fill, in: .capsule)
            .contentShape(.capsule)
    }
}
