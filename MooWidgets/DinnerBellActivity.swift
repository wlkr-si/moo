import ActivityKit
import AlarmKit
import SwiftUI
import WidgetKit

/// The Dinner bell on the Lock Screen and in the Dynamic Island: "Time to feed" while a bell rings.
/// AlarmKit draws Stop; this is only the look.
struct DinnerBellActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: AlarmAttributes<BellMetadata>.self) { _ in
            BellLockScreen()
                .activityBackgroundTint(Palette.background)
                .activitySystemActionForegroundColor(Palette.text)
        } dynamicIsland: { _ in
            DynamicIsland {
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
                    BellStatus(font: .title3.weight(.heavy), color: Palette.butter)
                        .frame(maxHeight: .infinity)
                        .night()
                }
            } compactLeading: {
                BellDaisy(size: 24).night()
            } compactTrailing: {
                BellStatus(font: .subheadline.weight(.bold), color: Palette.butter).night()
            } minimal: {
                BellDaisy(size: 24).night()
            }
            .keylineTint(Palette.butter)
        }
    }
}

/// The Lock Screen banner: Daisy on her halo, "Time to feed" and a bell.
private struct BellLockScreen: View {
    var body: some View {
        HStack(spacing: 14) {
            BellDaisy(size: 52)
            Text("Time to feed").font(.title2.weight(.heavy))
                .foregroundStyle(Palette.text)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Spacer(minLength: 8)
            BellStatus(font: .title2.weight(.heavy), color: Palette.text)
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

/// The bell beside "Time to feed".
private struct BellStatus: View {
    let font: Font
    let color: Color

    var body: some View {
        Image(systemName: "bell.fill")
            .font(font)
            .foregroundStyle(color)
            .accessibilityHidden(true)
    }
}

private extension View {
    /// The Dynamic Island is always black, so it takes Moo's night colors.
    func night() -> some View {
        environment(\.colorScheme, .dark)
    }
}
