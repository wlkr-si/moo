import SwiftUI

/// A bell's time, read at a glance at 3 AM: the digits big, AM or PM small and quiet.
/// Follows the phone's 12 or 24 hour setting.
struct BellClock: View {
    let hour: Int
    let minute: Int
    var font: Font = .largeTitle.weight(.bold)
    var color: Color = Palette.text

    var body: some View {
        Text(clock)
            .font(font)
            .foregroundStyle(color)
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.5)
    }

    private var clock: AttributedString {
        var text = Bell(hour: hour, minute: minute).date().formatted(.dateTime.hour().minute().attributedStyle)
        for (field, range) in text.runs[\.dateField] where field == .amPM {
            text[range].font = .title3.weight(.semibold)
            text[range].foregroundColor = Palette.quiet
        }
        return text
    }
}
