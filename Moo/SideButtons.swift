import SwiftUI

/// The two big buttons. Left is always on the left. The side she fed on last is filled, like a selected
/// switch; tapping a side logs it and the fill slides to the side she tapped. No fill before the first feed.
struct SideButtons: View {
    let selected: Side?
    let onLog: (Side) -> Void

    @ScaledMetric(relativeTo: .largeTitle) private var height: CGFloat = 196
    private let gap: CGFloat = 10
    private let shape = RoundedRectangle(cornerRadius: 40, style: .continuous)

    var body: some View {
        GeometryReader { geo in
            let width = (geo.size.width - gap) / 2
            ZStack(alignment: .topLeading) {
                HStack(spacing: gap) {
                    ForEach(Side.allCases, id: \.self) { _ in
                        shape
                            .fill(Palette.card)
                            .overlay(shape.strokeBorder(Palette.hairline, lineWidth: 1.5))
                    }
                }
                shape
                    .fill(Palette.selected)
                    .frame(width: width)
                    .offset(x: selected == .right ? width + gap : 0)
                    .opacity(selected == nil ? 0 : 1)
                HStack(spacing: gap) {
                    ForEach(Side.allCases, id: \.self) { side in
                        Button {
                            onLog(side)
                        } label: {
                            label(for: side)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .contentShape(shape)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityLabel(side == selected ? "Log \(side.name.lowercased()) side, last used" : "Log \(side.name.lowercased()) side")
                        .accessibilityAddTraits(side == selected ? .isSelected : [])
                    }
                }
            }
            .animation(.snappy, value: selected)
        }
        .frame(height: min(max(height, 160), 260))
    }

    private func label(for side: Side) -> some View {
        let isSelected = side == selected
        return Text(side.name)
            .font(.largeTitle.weight(isSelected ? .heavy : .bold))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .foregroundStyle(isSelected ? Palette.onSelected : Palette.text)
    }
}

private struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.snappy(duration: 0.2), value: configuration.isPressed)
    }
}
