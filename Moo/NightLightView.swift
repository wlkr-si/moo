import SwiftUI
import UIKit

/// A dim, warm glow for a dark nursery: the side she fed on last and the time since, faintly. Tap anywhere to leave.
struct NightLightView: View {
    let last: Feeding?
    let now: Date
    let dismiss: () -> Void

    var body: some View {
        ZStack {
            RadialGradient(
                colors: [Palette.NightLight.center, Palette.NightLight.middle, Palette.NightLight.edge],
                center: .center,
                startRadius: 0,
                endRadius: 560
            )
            .ignoresSafeArea()

            if let last {
                VStack(spacing: 6) {
                    Text(last.side.name)
                        .font(.system(size: 76, weight: .heavy, design: .rounded))
                        .opacity(0.7)
                    Text(MooTime.ago(since: last.date, now: now))
                        .font(.title2.weight(.semibold))
                        .monospacedDigit()
                        .opacity(0.66)
                }
                .foregroundStyle(Palette.NightLight.text)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: dismiss)
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(last.map { "Night light. \($0.side.name) last" } ?? "Night light")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { dismiss() }
    }
}
