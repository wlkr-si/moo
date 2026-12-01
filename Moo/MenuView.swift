import SwiftUI
import UIKit

/// Where a menu card leads, when it opens as a sheet.
enum MenuDestination: String, Identifiable {
    case history, appIcon, timer, lockScreen, settings, about
    var id: String { rawValue }
}

/// The menu behind the four-squares button: a bento of sticker-colored cards,
/// each a small preview of where it goes. Meant to make her smile.
struct MenuView: View {
    let close: () -> Void
    let open: (MenuDestination) -> Void
    let nightLight: () -> Void

    @Environment(FeedStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false
    @State private var taps = 0
    @AppStorage(TimerSettings.Key.reminderEnabled, store: TimerSettings.store) private var reminderOn = false
    @AppStorage(TimerSettings.Key.reminderMinutes, store: TimerSettings.store) private var reminderMinutes = 180

    private var today: [Feeding] {
        store.feedings.filter { Calendar.current.isDateInToday($0.date) }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                header
                    .padding(.bottom, 6)
                historyCard
                    .frame(height: 168)
                    .pop(0, shown, reduceMotion)
                HStack(spacing: 12) {
                    nightCard
                        .pop(1, shown, reduceMotion)
                    VStack(spacing: 12) {
                        iconCard
                            .pop(2, shown, reduceMotion)
                        daisyCard
                            .pop(3, shown, reduceMotion)
                    }
                }
                .frame(height: 284)
                HStack(spacing: 12) {
                    timerCard
                    lockCard
                }
                .frame(height: 150)
                .pop(4, shown, reduceMotion)
                HStack(spacing: 12) {
                    settingsCard
                    aboutCard
                }
                .frame(height: 72)
                .pop(5, shown, reduceMotion)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Palette.background.ignoresSafeArea())
        .sensoryFeedback(.selection, trigger: taps)
        .onAppear { shown = true }
    }

    // MARK: Header

    private var header: some View {
        HStack(spacing: 10) {
            Image("IconSpot")
                .resizable()
                .frame(width: 34, height: 34)
                .clipShape(.rect(cornerRadius: 9, style: .continuous))
                .accessibilityHidden(true)
            Text("Moo")
                .font(.system(size: 30, weight: .heavy, design: .rounded))
                .foregroundStyle(Palette.text)
            Spacer()
            Button(action: close) {
                Image(systemName: "xmark")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Palette.text)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.interactive(), in: .circle)
            .accessibilityLabel("Close")
        }
        .padding(.top, 8)
    }

    // MARK: Cards

    private var historyCard: some View {
        Button { tap(); open(.history) } label: {
            HStack(spacing: 18) {
                DayRing(feedings: today, surface: Palette.tileClover)
                    .frame(width: 100, height: 100)
                VStack(alignment: .leading, spacing: 6) {
                    Text("History")
                        .font(.title3.weight(.heavy))
                    if today.isEmpty {
                        Text("Not a single moo yet.")
                            .font(.callout)
                            .fontDesign(.serif)
                            .italic()
                            .foregroundStyle(Palette.quiet)
                    } else {
                        Text("Today")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Palette.quiet)
                        ForEach(today.prefix(3)) { feeding in
                            HStack(spacing: 7) {
                                Image(systemName: feeding.side == .left ? "l.circle" : "r.circle.fill")
                                    .font(.subheadline)
                                Text(MooTime.clock(feeding.date))
                                    .font(.subheadline.weight(.semibold))
                                    .monospacedDigit()
                                    .foregroundStyle(Palette.quiet)
                            }
                        }
                    }
                }
                Spacer(minLength: 0)
            }
            .foregroundStyle(Palette.text)
            .padding(18)
        }
        .buttonStyle(StickerStyle(tint: Palette.tileClover, tilt: 0))
        .accessibilityLabel("History, \(today.count) \(today.count == 1 ? "feed" : "feeds") today")
    }

    private var nightCard: some View {
        Button { tap(); nightLight() } label: {
            ZStack(alignment: .bottomLeading) {
                RadialGradient(
                    colors: [Color(red: 0.42, green: 0.24, blue: 0.08), Palette.NightLight.middle, Palette.NightLight.edge],
                    center: UnitPoint(x: 0.5, y: 0.36),
                    startRadius: 0,
                    endRadius: 190
                )
                Image(systemName: "sparkle")
                    .font(.system(size: 11))
                    .foregroundStyle(Palette.NightLight.text.opacity(0.5))
                    .offset(x: 118, y: -210)
                Image(systemName: "sparkle")
                    .font(.system(size: 7))
                    .foregroundStyle(Palette.NightLight.text.opacity(0.4))
                    .offset(x: 30, y: -236)
                Image(systemName: "lamp.table.fill")
                    .font(.system(size: 46))
                    .foregroundStyle(Palette.NightLight.text)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .offset(y: -18)
                Text("Night light")
                    .font(.title3.weight(.heavy))
                    .foregroundStyle(Palette.NightLight.text)
                    .padding(18)
            }
        }
        .buttonStyle(StickerStyle(tint: Palette.NightLight.edge, tilt: -1.2))
        .accessibilityLabel("Night light")
    }

    private var iconCard: some View {
        let current = Self.currentIconName
        let order = ["Butter", "Daisy", "Spot"].sorted { a, _ in a != current }
        return Button { tap(); open(.appIcon) } label: {
            VStack(alignment: .leading, spacing: 8) {
                ZStack {
                    ForEach(Array(order.enumerated()), id: \.element) { index, name in
                        Image("Icon" + name)
                            .resizable()
                            .frame(width: 46, height: 46)
                            .clipShape(.rect(cornerRadius: 11, style: .continuous))
                            .shadow(color: .black.opacity(0.14), radius: 3, y: 2)
                            .rotationEffect(.degrees(Double(index - 1) * 13))
                            .offset(x: CGFloat(index - 1) * 22)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 62)
                .padding(.top, 4)
                Spacer(minLength: 0)
                Text("App Icon")
                    .font(.headline.weight(.heavy))
                Text(current)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Palette.quiet)
            }
            .foregroundStyle(Palette.text)
            .padding(16)
        }
        .buttonStyle(StickerStyle(tint: Palette.tileBlush, tilt: 1.4))
        .accessibilityLabel("App Icon, \(current)")
    }

    private var daisyCard: some View {
        ZStack(alignment: .topLeading) {
            Palette.tileButter
            DaisyView(size: 118, interactive: true, showsHalo: false)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                .offset(x: 10, y: 26)
            Text("Daisy")
                .font(.headline.weight(.heavy))
                .foregroundStyle(Palette.text)
                .padding(16)
                .allowsHitTesting(false)
        }
        .clipShape(.rect(cornerRadius: 28, style: .continuous))
        .shadow(color: .black.opacity(0.12), radius: 12, y: 6)
        .rotationEffect(.degrees(-1))
    }

    private var timerStatus: String {
        guard reminderOn else { return "Off" }
        let settings = TimerSettings(reminderEnabled: true, reminderMinutes: reminderMinutes)
        if let date = FeedReminder.fireDate(after: store.last, settings: settings, now: store.now) {
            return "Nudge at \(MooTime.clock(date))"
        }
        return "Every \(MooTime.intervalShort(minutes: reminderMinutes))"
    }

    private var timerCard: some View {
        Button { tap(); open(.timer) } label: {
            VStack(alignment: .leading, spacing: 2) {
                Image(systemName: reminderOn ? "bell.badge.fill" : "timer")
                    .font(.system(size: 30, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
                    .padding(.bottom, 6)
                Spacer(minLength: 0)
                Text("Timer")
                    .font(.headline.weight(.heavy))
                Text(timerStatus)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Palette.quiet)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(Palette.text)
            .padding(16)
        }
        .buttonStyle(StickerStyle(tint: Palette.tilePeach, tilt: -1))
        .accessibilityLabel("Timer, \(timerStatus)")
    }

    private var lockCard: some View {
        Button { tap(); open(.lockScreen) } label: {
            VStack(alignment: .leading, spacing: 0) {
                LockPreview(compact: true)
                    .frame(height: 64)
                Spacer(minLength: 0)
                Text("Lock Screen")
                    .font(.headline.weight(.heavy))
                    .foregroundStyle(Palette.text)
            }
            .padding(14)
        }
        .buttonStyle(StickerStyle(tint: Palette.card, tilt: 1))
        .accessibilityLabel("Lock Screen widget")
    }

    private var settingsCard: some View {
        Button { tap(); open(.settings) } label: {
            HStack(spacing: 10) {
                Image(systemName: "gearshape.fill")
                    .font(.title3)
                Text("Settings")
                    .font(.headline.weight(.heavy))
                Spacer(minLength: 0)
            }
            .foregroundStyle(Palette.text)
            .padding(.horizontal, 18)
            .frame(maxHeight: .infinity)
        }
        .buttonStyle(StickerStyle(tint: Palette.tileLilac, tilt: 0.8))
        .accessibilityLabel("Settings")
    }

    private var aboutCard: some View {
        Button { tap(); open(.about) } label: {
            ZStack(alignment: .leading) {
                HideSpots()
                    .frame(width: 84, height: 72)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                Text("About")
                    .font(.headline.weight(.heavy))
                    .foregroundStyle(Palette.text)
                    .padding(.leading, 18)
            }
            .frame(maxHeight: .infinity)
        }
        .buttonStyle(StickerStyle(tint: Palette.tileSpots, tilt: -0.8))
        .accessibilityLabel("About Moo")
    }

    private func tap() { taps += 1 }

    static var currentIconName: String {
        switch UIApplication.shared.alternateIconName {
        case "AppIcon-Daisy": "Daisy"
        case "AppIcon-Butter": "Butter"
        default: "Spot"
        }
    }
}

/// A card that feels like a sticker: its own color, soft shadow, a slight tilt that straightens when pressed.
private struct StickerStyle: ButtonStyle {
    let tint: Color
    let tilt: Double

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(tint)
            .clipShape(.rect(cornerRadius: 28, style: .continuous))
            .shadow(color: .black.opacity(0.12), radius: 12, y: 6)
            .rotationEffect(.degrees(configuration.isPressed ? 0 : tilt))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.62), value: configuration.isPressed)
    }
}

private extension View {
    /// Cards pop in one after another when the menu opens. Reduce Motion: a plain fade.
    func pop(_ index: Int, _ shown: Bool, _ reduceMotion: Bool) -> some View {
        self
            .opacity(shown ? 1 : 0)
            .scaleEffect(shown || reduceMotion ? 1 : 0.92)
            .offset(y: shown || reduceMotion ? 0 : 14)
            .animation(
                reduceMotion ? .easeOut(duration: 0.2) : .spring(response: 0.42, dampingFraction: 0.72).delay(0.04 + Double(index) * 0.04),
                value: shown
            )
    }
}

/// Soft cow spots, the same shape language as the icon.
struct HideSpots: View {
    var body: some View {
        Canvas { context, size in
            let spots: [(CGFloat, CGFloat, CGFloat, CGFloat, Double)] = [
                (0.18, 0.30, 26, 19, -20), (0.55, 0.72, 34, 24, 15), (0.86, 0.26, 22, 16, 30), (0.92, 0.88, 14, 10, -10), (0.38, 0.08, 12, 9, 0),
            ]
            for (x, y, w, h, angle) in spots {
                var spot = context
                spot.translateBy(x: x * size.width, y: y * size.height)
                spot.rotate(by: .degrees(angle))
                spot.fill(Path(ellipseIn: CGRect(x: -w / 2, y: -h / 2, width: w, height: h)), with: .color(Palette.text.opacity(0.85)))
            }
        }
        .accessibilityHidden(true)
    }
}

/// A tiny Lock Screen with the Moo widget on it.
struct LockPreview: View {
    var compact = false

    var body: some View {
        ZStack {
            RadialGradient(colors: [Color(red: 0.71, green: 0.41, blue: 0.25), .clear], center: UnitPoint(x: 0.8, y: 1.1), startRadius: 0, endRadius: 140)
                .background(LinearGradient(colors: [Color(red: 0.34, green: 0.26, blue: 0.42), Color(red: 0.07, green: 0.05, blue: 0.09)], startPoint: .topLeading, endPoint: .bottomTrailing))
            VStack(alignment: .leading, spacing: compact ? 4 : 7) {
                if !compact {
                    HStack(spacing: 4) {
                        Image("moo.cow")
                        Text("Left").fontWeight(.bold)
                        Text("· 2h 14m ago").fontWeight(.semibold).opacity(0.75)
                    }
                    .font(.footnote)
                }
                HStack(spacing: 5) {
                    Text("Left")
                        .foregroundStyle(Color(red: 0.23, green: 0.18, blue: 0.27))
                        .frame(maxWidth: .infinity, minHeight: compact ? 40 : 36)
                        .background(.white.opacity(0.93), in: .capsule)
                    Text("Right")
                        .frame(maxWidth: .infinity, minHeight: compact ? 40 : 36)
                        .overlay(Capsule().strokeBorder(.white.opacity(0.62), lineWidth: 1.6))
                }
                .font((compact ? Font.footnote : .subheadline).weight(.heavy))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, compact ? 12 : 0)
            .frame(maxWidth: compact ? .infinity : 190)
        }
        .clipShape(.rect(cornerRadius: compact ? 18 : 24, style: .continuous))
        .accessibilityHidden(true)
    }
}
