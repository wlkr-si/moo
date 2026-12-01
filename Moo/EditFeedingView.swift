import SwiftUI

/// Change the side or the time of one feed.
struct EditFeedingView: View {
    @Environment(FeedStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var feeding: Feeding

    init(feeding: Feeding) {
        _feeding = State(initialValue: feeding)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Picker("Side", selection: $feeding.side) {
                    ForEach(Side.allCases, id: \.self) { side in
                        Text(side.name).tag(side)
                    }
                }
                .pickerStyle(.segmented)

                DatePicker("Time", selection: $feeding.date, in: ...Date.now, displayedComponents: [.date, .hourAndMinute])
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .background(Palette.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                        .accessibilityLabel("Cancel")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        store.update(feeding)
                        dismiss()
                    } label: {
                        Image(systemName: "checkmark")
                    }
                    .accessibilityLabel("Save")
                }
            }
            .tint(Palette.text)
        }
        .presentationDetents([.medium])
        .presentationBackground(Palette.background)
    }
}
