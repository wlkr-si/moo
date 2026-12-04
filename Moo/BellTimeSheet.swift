import SwiftUI

/// Adds a feed time, or changes or deletes one: an hour and minute wheel, like the Clock app.
struct BellTimeSheet: View {
    /// What the sheet is for: a new time starting at a suggested hour, or a bell she already has.
    enum Purpose: Identifiable {
        case add(hour: Int, minute: Int)
        case change(Bell)

        var id: String {
            switch self {
            case .add: "add"
            case .change(let bell): bell.id.uuidString
            }
        }
    }

    @Environment(DinnerBell.self) private var bell
    @Environment(\.dismiss) private var dismiss
    let purpose: Purpose
    @State private var time: Date

    init(_ purpose: Purpose) {
        self.purpose = purpose
        let start = switch purpose {
        case .add(let hour, let minute): Bell(hour: hour, minute: minute).date()
        case .change(let bell): bell.date()
        }
        _time = State(initialValue: start)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                if case .change(let changing) = purpose {
                    Button {
                        Task { await bell.delete(changing.id) }
                        dismiss()
                    } label: {
                        Label("Delete", systemImage: "trash").font(.body.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 52)
                            .background(Palette.card, in: .capsule)
                    }
                    .buttonStyle(.plain)
                }
                Spacer(minLength: 0)
            }
            .foregroundStyle(Palette.text)
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .background(Palette.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                        .accessibilityLabel("Cancel")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(action: save) { Image(systemName: "checkmark") }
                        .accessibilityLabel("Save")
                }
            }
            .tint(Palette.text)
        }
        .presentationDetents([.medium])
        .presentationBackground(Palette.background)
    }

    private func save() {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: time)
        let hour = parts.hour ?? 0
        let minute = parts.minute ?? 0
        Task {
            switch purpose {
            case .add: await bell.add(hour: hour, minute: minute)
            case .change(let changing): await bell.change(changing.id, hour: hour, minute: minute)
            }
        }
        dismiss()
    }
}
