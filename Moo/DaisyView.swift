import SwiftUI

/// Daisy, the mascot. Awake and blinking from 7 AM to 9 PM, asleep overnight, whatever the appearance.
/// Dark Mode only changes her colors. Tap her while she is awake for a soft moo and a wiggle.
/// In winter she wears a knit hat and scarf.
struct DaisyView: View {
    var size: CGFloat = 180
    var interactive = true
    var showsHalo = true

    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var blinking = false
    @State private var wiggles = 0
    @State private var moos = 0
    @State private var taps = 0
    @State private var nods = 0
    @State private var clock = Date.now

    private var asleep: Bool { Self.isSleepTime(clock) }

    /// Overnight, when a moo could wake the baby.
    nonisolated static func isSleepTime(_ date: Date) -> Bool {
        let hour = Calendar.current.component(.hour, from: date)
        return hour >= 21 || hour < 7
    }

    /// December through February, except where those months are summer.
    static func isWinter(_ date: Date, region: Locale.Region? = Locale.current.region) -> Bool {
        let month = Calendar.current.component(.month, from: date)
        guard month == 12 || month <= 2 else { return false }
        return !southernRegions.contains(region?.identifier ?? "")
    }

    private static let southernRegions: Set<String> = [
        "AR", "AU", "BO", "BR", "BW", "CL", "FJ", "LS", "MG", "MU", "MZ", "NA", "NZ", "PE", "PY", "SZ", "UY", "ZA", "ZM", "ZW",
    ]

    private var winter: Bool { Self.isWinter(clock) }

    /// Asleep, she always wears her night colors; awake, the appearance decides.
    private var nightColors: Bool { asleep || scheme == .dark }

    private var imageName: String {
        if asleep { return "DaisyAsleep" }
        if scheme == .dark { return blinking ? "DaisyAsleep" : "DaisyNight" }
        return blinking ? "DaisyBlink" : "Daisy"
    }

    var body: some View {
        ZStack {
            Circle()
                .fill(showsHalo ? Palette.halo : .clear)
                .frame(width: size * 0.78, height: size * 0.78)
            ZStack {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                if winter {
                    Image(nightColors ? "DaisyWinterNight" : "DaisyWinter")
                        .resizable()
                        .scaledToFit()
                }
            }
                .frame(width: size, height: size)
                .keyframeAnimator(initialValue: 0.0, trigger: wiggles) { content, angle in
                    content.rotationEffect(.degrees(angle), anchor: .bottom)
                } keyframes: { _ in
                    SpringKeyframe(7, duration: 0.14, spring: .snappy)
                    SpringKeyframe(-4, duration: 0.14, spring: .snappy)
                    SpringKeyframe(0, duration: 0.3, spring: .bouncy)
                }
                .keyframeAnimator(initialValue: 1.0, trigger: nods) { content, scale in
                    content.scaleEffect(scale, anchor: .bottom)
                } keyframes: { _ in
                    CubicKeyframe(0.96, duration: 0.25)
                    CubicKeyframe(1.0, duration: 0.45)
                }
        }
        .frame(width: size, height: size)
        .overlay(alignment: .topTrailing) {
            Text("moo.").serifItalic(.body)
                .foregroundStyle(Palette.quiet)
                .keyframeAnimator(initialValue: MooFloat(), trigger: moos) { content, value in
                    content.opacity(value.opacity).offset(y: value.y)
                } keyframes: { _ in
                    KeyframeTrack(\.opacity) {
                        CubicKeyframe(1, duration: 0.2)
                        CubicKeyframe(1, duration: 0.6)
                        CubicKeyframe(0, duration: 0.5)
                    }
                    KeyframeTrack(\.y) {
                        CubicKeyframe(reduceMotion ? 0 : -28, duration: 1.3)
                    }
                }
                .offset(x: -size * 0.02, y: size * 0.12)
                .accessibilityHidden(true)
        }
        .contentShape(Circle())
        .onTapGesture { if interactive { tap() } }
        .sensoryFeedback(.impact(flexibility: .soft), trigger: taps)
        .task(id: asleep) { await blinkLoop() }
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(60))
                clock = .now
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(winter ? "Daisy, in her winter hat and scarf" : "Daisy")
        .accessibilityAddTraits(interactive ? .isButton : [])
    }

    private func tap() {
        taps += 1
        if asleep {
            nods += 1
            return
        }
        MooSound.play()
        moos += 1
        if !reduceMotion { wiggles += 1 }
    }

    private func blinkLoop() async {
        guard !asleep else { return }
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(Double.random(in: 4...7)))
            guard !Task.isCancelled else { return }
            blinking = true
            try? await Task.sleep(for: .milliseconds(140))
            blinking = false
        }
    }
}

private struct MooFloat {
    var opacity: Double = 0
    var y: Double = 0
}
