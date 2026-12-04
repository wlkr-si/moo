import SwiftUI

/// Moo, in a few words.
struct AboutView: View {
    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
    }

    var body: some View {
        VStack(spacing: 10) {
            iconImage("IconSpot", size: 76, radius: 18)
                .shadow(color: .black.opacity(0.14), radius: 6, y: 3)
                .padding(.top, 30)
                .accessibilityHidden(true)
            Text("Moo").font(.title.weight(.heavy))
            Text("No account. No ads. No bull.").serifItalic(.title3)
            Text("Version \(version) · Free and open source").styled(.subheadline, Palette.quiet)
            HStack(spacing: 10) {
                link("Privacy", "https://moo.wlkr.si/privacy/")
                link("Source code", "https://github.com/wlkr-si/moo")
            }
            .padding(.top, 8)
            Spacer(minLength: 0)
        }
        .foregroundStyle(Palette.text)
        .frame(maxWidth: .infinity)
        .mooSheet()
    }

    private func link(_ title: String, _ url: String) -> some View {
        Link(destination: URL(string: url)!) {
            Text(title).styled(.subheadline.weight(.bold), Palette.text)
                .padding(.horizontal, 16)
                .frame(height: 40)
                .background(Palette.card, in: .capsule)
                .overlay(Capsule().strokeBorder(Palette.hairline, lineWidth: 1))
        }
    }
}
