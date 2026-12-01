import SwiftUI
import UIKit

/// Spot, Daisy or Butter on the Home Screen.
struct IconPicker: View {
    @State private var current = UIApplication.shared.alternateIconName

    private let icons: [(name: String, key: String?, preview: String)] = [
        ("Spot", nil, "IconSpot"),
        ("Daisy", "AppIcon-Daisy", "IconDaisy"),
        ("Butter", "AppIcon-Butter", "IconButter"),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("App Icon")
                .font(.title2.weight(.heavy))
                .foregroundStyle(Palette.text)
            HStack(spacing: 20) {
                ForEach(icons, id: \.name) { icon in
                    Button {
                        choose(icon.key)
                    } label: {
                        VStack(spacing: 8) {
                            Image(icon.preview)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 66, height: 66)
                                .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                                .padding(4)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 19, style: .continuous)
                                        .strokeBorder(Palette.text, lineWidth: current == icon.key ? 2.5 : 0)
                                )
                            Text(icon.name)
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(Palette.text)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(icon.name)
                    .accessibilityAddTraits(current == icon.key ? .isSelected : [])
                }
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .presentationDetents([.height(240)])
        .presentationBackground(Palette.background)
        .sensoryFeedback(.selection, trigger: current)
    }

    private func choose(_ key: String?) {
        guard key != current else { return }
        Task {
            do {
                try await UIApplication.shared.setAlternateIconName(key)
                current = key
            } catch {
                current = UIApplication.shared.alternateIconName
            }
        }
    }
}
