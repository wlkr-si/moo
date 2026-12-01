import SwiftUI

/// The two big buttons. Left is always on the left. The next side carries the solid fill and the "Next" tag,
/// and the fill slides across when a side is logged.
struct SideButtons: View {
    let next: Side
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
                    .fill(Palette.next)
                    .frame(width: width)
                    .offset(x: next == .left ? 0 : width + gap)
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
                        .accessibilityLabel(side == next ? "Log \(side.name.lowercased()) side, next" : "Log \(side.name.lowercased()) side")
                    }
                }
            }
            .animation(.snappy, value: next)
        }
        .frame(height: min(max(height, 160), 260))
    }

    private func label(for side: Side) -> some View {
        let isNext = side == next
        return VStack(spacing: 2) {
            Text("Next")
                .font(.callout.weight(.semibold))
                .opacity(isNext ? 0.7 : 0)
            Text(side.name)
                .font(.largeTitle.weight(isNext ? .heavy : .bold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text("Next")
                .font(.callout.weight(.semibold))
                .hidden()
        }
        .foregroundStyle(isNext ? Palette.onNext : Palette.text)
    }
}

private struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.snappy(duration: 0.2), value: configuration.isPressed)
    }
}
