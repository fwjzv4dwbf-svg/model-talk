import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TimeSlot.startTime) private var timeSlots: [TimeSlot]

    @State private var isPresentingNewTimeSlot = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(timeSlots) { timeSlot in
                    NavigationLink(value: timeSlot) {
                        TimeSlotRowView(timeSlot: timeSlot)
                    }
                }
                .onDelete(perform: deleteTimeSlots)
            }
            .navigationTitle("時間帯ごとのToDo")
            .navigationDestination(for: TimeSlot.self) { timeSlot in
                TimeSlotDetailView(timeSlot: timeSlot)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isPresentingNewTimeSlot = true
                    } label: {
                        Label("時間帯を追加", systemImage: "plus")
                    }
                }
            }
            .overlay {
                if timeSlots.isEmpty {
                    ContentUnavailableView(
                        "時間帯がありません",
                        systemImage: "clock",
                        description: Text("右上の + から時間帯を追加してください")
                    )
                }
            }
            .sheet(isPresented: $isPresentingNewTimeSlot) {
                TimeSlotFormView(timeSlot: nil)
            }
        }
    }

    private func deleteTimeSlots(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(timeSlots[index])
        }
        modelContext.saveAndReloadWidgets()
    }
}

struct TimeSlotRowView: View {
    let timeSlot: TimeSlot

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(timeSlot.title)
                .font(.headline)
            Text("\(timeSlot.startTime.formatted(date: .omitted, time: .shortened)) - \(timeSlot.endTime.formatted(date: .omitted, time: .shortened))")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            let remaining = timeSlot.todoItems.filter { !$0.isCompleted }.count
            if !timeSlot.todoItems.isEmpty {
                Text("未完了 \(remaining) / 全 \(timeSlot.todoItems.count) 件")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [TimeSlot.self, ToDoItem.self], inMemory: true)
}
