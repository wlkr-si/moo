import SwiftUI

/// Follow the phone, Auto (dark while Daisy sleeps, 9 PM to 7 AM), Light or Dark. Stored on this device only.
enum Appearance: String, CaseIterable, Identifiable {
    case system, auto, light, dark

    static let storageKey = "moo.appearance"

    var id: String { rawValue }
    var name: String { rawValue.capitalized }

    func scheme(at date: Date) -> ColorScheme? {
        switch self {
        case .system: nil
        case .auto: DaisyView.isSleepTime(date) ? .dark : .light
        case .light: .light
        case .dark: .dark
        }
    }
}

/// The few things worth choosing: how Moo looks and whether Daisy moos.
struct SettingsView: View {
    @AppStorage(Appearance.storageKey) private var appearance = Appearance.system.rawValue
    @AppStorage(MooSound.enabledKey) private var mooSound = true

    var body: some View {
        settingsSheet("Settings", spacing: 22) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Appearance").styled(.subheadline.weight(.semibold), Palette.quiet)
                segmentedPicker("Appearance", selection: $appearance, options: Appearance.allCases, id: \.id) {
                    Text($0.name).tag($0.rawValue)
                }
            }
            Toggle(isOn: $mooSound) {
                Text("Daisy's moo").font(.body.weight(.semibold))
            }
            .tint(Palette.selected)
            .padding(16)
            .background(Palette.card, in: .rect(cornerRadius: 20, style: .continuous))
        }
    }
}

@MainActor
func settingsSheet<Content: View>(_ title: LocalizedStringKey, spacing: CGFloat, @ViewBuilder content: () -> Content) -> some View {
    VStack(alignment: .leading, spacing: spacing) {
        sheetTitle(title).padding(.top, 26)
        content()
        Spacer(minLength: 0)
    }
    .foregroundStyle(Palette.text)
    .padding(.horizontal, 22)
    .mooSheet()
}

func segmentedPicker<Option, ID: Hashable, Tag: Hashable>(
    _ title: LocalizedStringKey, selection: Binding<Tag>, options: [Option],
    id: KeyPath<Option, ID>, label: @escaping (Option) -> some View
) -> some View {
    Picker(title, selection: selection) {
        ForEach(options, id: id, content: label)
    }
    .pickerStyle(.segmented)
}
