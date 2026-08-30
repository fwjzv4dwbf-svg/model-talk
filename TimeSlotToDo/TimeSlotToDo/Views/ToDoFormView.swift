import SwiftUI
import SwiftData

struct ToDoFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let timeSlot: TimeSlot
    let item: ToDoItem?

    @State private var title: String

    init(timeSlot: TimeSlot, item: ToDoItem?) {
        self.timeSlot = timeSlot
        self.item = item
        _title = State(initialValue: item?.title ?? "")
    }

    private var isValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("タスク内容", text: $title)
                    .listRowBackground(Theme.cardBackground)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle(item == nil ? "タスクを追加" : "タスクを編集")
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
        if let item {
            item.title = trimmedTitle
        } else {
            let newItem = ToDoItem(title: trimmedTitle, timeSlot: timeSlot)
            modelContext.insert(newItem)
        }
        modelContext.saveAndSync()
        dismiss()
    }
}

#Preview {
    let timeSlot = TimeSlot(title: "午前ワーク", startTime: .now, endTime: .now)
    return ToDoFormView(timeSlot: timeSlot, item: nil)
        .modelContainer(for: [TimeSlot.self, ToDoItem.self], inMemory: true)
}
