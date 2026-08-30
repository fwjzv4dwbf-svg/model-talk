import SwiftUI
import SwiftData

struct TimeSlotFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let timeSlot: TimeSlot?

    @State private var title: String
    @State private var startTime: Date
    @State private var endTime: Date

    init(timeSlot: TimeSlot?) {
        self.timeSlot = timeSlot
        _title = State(initialValue: timeSlot?.title ?? "")
        _startTime = State(initialValue: timeSlot?.startTime ?? Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: .now) ?? .now)
        _endTime = State(initialValue: timeSlot?.endTime ?? Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: .now) ?? .now)
    }

    private var isValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("時間帯名") {
                    TextField("例: 午前ワーク", text: $title)
                }
                .listRowBackground(Theme.cardBackground)

                Section("時間") {
                    DatePicker("開始時間", selection: $startTime, displayedComponents: .hourAndMinute)
                    DatePicker("終了時間", selection: $endTime, displayedComponents: .hourAndMinute)
                }
                .listRowBackground(Theme.cardBackground)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle(timeSlot == nil ? "時間帯を追加" : "時間帯を編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                        .disabled(!isValid)
                }
            }
        }
    }

    private func save() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if let timeSlot {
            timeSlot.title = trimmedTitle
            timeSlot.startTime = startTime
            timeSlot.endTime = endTime
        } else {
            let newTimeSlot = TimeSlot(title: trimmedTitle, startTime: startTime, endTime: endTime)
            modelContext.insert(newTimeSlot)
        }
        modelContext.saveAndSync()
        dismiss()
    }
}

#Preview {
    TimeSlotFormView(timeSlot: nil)
        .modelContainer(for: [TimeSlot.self, ToDoItem.self], inMemory: true)
}
