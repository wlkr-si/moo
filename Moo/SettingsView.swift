import SwiftUI

/// Light, Dark or follow the phone. Stored on this device only.
enum Appearance: String, CaseIterable, Identifiable {
    case system, light, dark

    static let storageKey = "moo.appearance"

    var id: String { rawValue }

    var name: String {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }

    var scheme: ColorScheme? {
        switch self {
        case .system: nil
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
        VStack(alignment: .leading, spacing: 22) {
            Text("Settings")
                .font(.title2.weight(.heavy))
                .padding(.top, 26)
            VStack(alignment: .leading, spacing: 10) {
                Text("Appearance")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Palette.quiet)
                Picker("Appearance", selection: $appearance) {
                    ForEach(Appearance.allCases) { option in
                        Text(option.name).tag(option.rawValue)
                    }
                }
                .pickerStyle(.segmented)
            }
            Toggle(isOn: $mooSound) {
                Text("Daisy's moo")
                    .font(.body.weight(.semibold))
            }
            .tint(Palette.selected)
            .padding(16)
            .background(Palette.card, in: .rect(cornerRadius: 20, style: .continuous))
            Spacer(minLength: 0)
        }
        .foregroundStyle(Palette.text)
        .padding(.horizontal, 22)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .presentationBackground(Palette.background)
    }
}
