import SwiftUI
import UIKit

enum MooIcon: String, CaseIterable {
    case spot = "Spot", daisy = "Daisy", butter = "Butter"
    case strawberry = "Strawberry", blueberry = "Blueberry", chocolate = "Chocolate"

    var name: String { rawValue }
    var preview: String { "Icon" + name }
    var alternateName: String? { self == .spot ? nil : "AppIcon-" + name }

    @MainActor static var current: Self {
        allCases.first { $0.alternateName == UIApplication.shared.alternateIconName } ?? .spot
    }
}

/// Spot, Daisy or one of the milk flavors on the Home Screen, three to a row.
struct IconPicker: View {
    @State private var current = UIApplication.shared.alternateIconName

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            sheetTitle("App Icon")
                .foregroundStyle(Palette.text)
            LazyVGrid(columns: Array(repeating: GridItem(.fixed(74), spacing: 20), count: 3), alignment: .leading, spacing: 16) {
                ForEach(MooIcon.allCases, id: \.self) { icon in
                    let key = icon.alternateName
                    Button(action: { choose(key) }) {
                        VStack(spacing: 8) {
                            Image(icon.preview)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 66, height: 66)
                                .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                                .padding(4)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 19, style: .continuous)
                                        .strokeBorder(Palette.text, lineWidth: current == key ? 2.5 : 0)
                                )
                            Text(icon.name).styled(.footnote.weight(.semibold), Palette.text)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(icon.name)
                    .accessibilityAddTraits(current == key ? .isSelected : [])
                }
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .presentationDetents([.height(340)])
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

func iconImage(_ name: String, size: CGFloat, radius: CGFloat) -> some View {
    Image(name)
        .resizable()
        .frame(width: size, height: size)
        .clipShape(.rect(cornerRadius: radius, style: .continuous))
}
