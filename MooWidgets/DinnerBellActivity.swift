import ActivityKit
import AlarmKit
import SwiftUI
import WidgetKit

/// The Dinner bell on the Lock Screen and in the Dynamic Island: "Time to feed" while a bell rings,
/// and the minutes left after "10 more minutes". AlarmKit draws the buttons; this is only the look.
struct DinnerBellActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: AlarmAttributes<BellMetadata>.self) { context in
            BellLockScreen(mode: context.state.mode)
                .activityBackgroundTint(Palette.background)
                .activitySystemActionForegroundColor(Palette.text)
        } dynamicIsland: { context in
            let mode = context.state.mode
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    BellDaisy(size: 46).night()
                }
                DynamicIslandExpandedRegion(.center) {
                    Text("Time to feed").font(.title3.weight(.heavy))
                        .fontDesign(.rounded)
                        .foregroundStyle(Palette.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxHeight: .infinity)
                        .night()
                }
                DynamicIslandExpandedRegion(.trailing) {
                    BellStatus(mode: mode, font: .title3.weight(.heavy), color: Palette.butter)
                        .frame(maxHeight: .infinity)
                        .night()
                }
            } compactLeading: {
                BellDaisy(size: 24).night()
            } compactTrailing: {
                BellStatus(mode: mode, font: .subheadline.weight(.bold), color: Palette.butter).night()
            } minimal: {
                BellDaisy(size: 24).night()
            }
            .keylineTint(Palette.butter)
        }
    }
}

/// The Lock Screen banner: Daisy on her halo, "Time to feed", and the countdown while it is snoozed.
private struct BellLockScreen: View {
    let mode: AlarmPresentationState.Mode

    var body: some View {
        HStack(spacing: 14) {
            BellDaisy(size: 52)
            Text("Time to feed").font(.title2.weight(.heavy))
                .foregroundStyle(Palette.text)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Spacer(minLength: 8)
            BellStatus(mode: mode, font: .title2.weight(.heavy), color: Palette.text)
        }
        .fontDesign(.rounded)
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
    }
}

/// Daisy's face on her halo, the same picture the app uses.
private struct BellDaisy: View {
    let size: CGFloat

    var body: some View {
        Image("Daisy")
            .resizable()
            .scaledToFit()
            .padding(size * 0.06)
            .frame(width: size, height: size)
            .background(Palette.halo, in: .circle)
            .accessibilityHidden(true)
    }
}

/// A bell while it rings; the time left, counting down, while it waits ten more minutes.
private struct BellStatus: View {
    let mode: AlarmPresentationState.Mode
    let font: Font
    let color: Color

    var body: some View {
        Group {
            switch mode {
            case .countdown(let countdown):
                Text(timerInterval: min(countdown.startDate, countdown.fireDate)...countdown.fireDate, countsDown: true)
                    .monospacedDigit()
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 96, alignment: .trailing)
            default:
                Image(systemName: "bell.fill")
                    .accessibilityHidden(true)
            }
        }
        .font(font)
        .fontDesign(.rounded)
        .foregroundStyle(color)
    }
}

private extension View {
    /// The Dynamic Island is always black, so it takes Moo's night colors.
    func night() -> some View {
        environment(\.colorScheme, .dark)
    }
}
