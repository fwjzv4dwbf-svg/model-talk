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
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                }
                .onDelete(perform: deleteTimeSlots)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Theme.background)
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
        .task {
            await NotificationScheduler.requestAuthorizationIfNeeded()
            NotificationScheduler.rescheduleAll(for: timeSlots)
        }
    }

    private func deleteTimeSlots(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(timeSlots[index])
        }
        modelContext.saveAndSync()
    }
}

struct TimeSlotRowView: View {
    let timeSlot: TimeSlot

    private var remainingCount: Int {
        timeSlot.todoItems.filter { !$0.isCompleted }.count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(timeSlot.title)
                    .font(.headline)
                Spacer()
                Text("\(timeSlot.startTime.formatted(date: .omitted, time: .shortened)) - \(timeSlot.endTime.formatted(date: .omitted, time: .shortened))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if !timeSlot.todoItems.isEmpty {
                HStack(spacing: 6) {
                    Circle()
                        .fill(remainingCount == 0 ? Theme.accent : Color.secondary.opacity(0.4))
                        .frame(width: 6, height: 6)
                    Text("未完了 \(remainingCount) / 全 \(timeSlot.todoItems.count) 件")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .cardStyle()
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [TimeSlot.self, ToDoItem.self], inMemory: true)
        .tint(Theme.accent)
        .preferredColorScheme(.dark)
}
