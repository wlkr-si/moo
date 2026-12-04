import SwiftUI

/// How to put Moo on the Lock Screen.
struct LockScreenHelpView: View {
    var body: some View {
        settingsSheet("Lock Screen", spacing: 18) {
            LockPreview()
                .frame(height: 128)
            VStack(alignment: .leading, spacing: 12) {
                step(1, "Touch and hold your Lock Screen")
                step(2, "Tap Customize, then Lock Screen")
                step(3, "Tap the row under the clock and pick Moo")
            }
        }
    }

    private func step(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text("\(number)").styled(.callout.weight(.heavy), Palette.onSelected)
                .frame(width: 26, height: 26)
                .background(Palette.selected, in: .circle)
            Text(text).font(.body.weight(.medium))
        }
    }
}
