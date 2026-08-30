import SwiftUI
import SwiftData

struct TimeSlotDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var timeSlot: TimeSlot

    @State private var isPresentingEditTimeSlot = false
    @State private var isPresentingNewToDo = false
    @State private var editingToDoItem: ToDoItem?

    private var sortedToDoItems: [ToDoItem] {
        timeSlot.todoItems.sorted { $0.title < $1.title }
    }

    var body: some View {
        List {
            Section {
                LabeledContent("時間") {
                    Text("\(timeSlot.startTime.formatted(date: .omitted, time: .shortened)) - \(timeSlot.endTime.formatted(date: .omitted, time: .shortened))")
                }
            }
            .listRowBackground(Theme.cardBackground)

            Section("ToDo") {
                ForEach(sortedToDoItems) { item in
                    ToDoRowView(item: item)
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                modelContext.delete(item)
                                modelContext.saveAndSync()
                            } label: {
                                Label("削除", systemImage: "trash")
                            }
                            Button {
                                editingToDoItem = item
                            } label: {
                                Label("編集", systemImage: "pencil")
                            }
                            .tint(Theme.accent)
                        }
                }

                if timeSlot.todoItems.isEmpty {
                    Text("この時間帯のタスクはありません")
                        .foregroundStyle(.secondary)
                }
            }
            .listRowBackground(Theme.cardBackground)
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle(timeSlot.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        isPresentingEditTimeSlot = true
                    } label: {
                        Label("時間帯を編集", systemImage: "pencil")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
            ToolbarItem(placement: .bottomBar) {
                Button {
                    isPresentingNewToDo = true
                } label: {
                    Label("タスクを追加", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $isPresentingEditTimeSlot) {
            TimeSlotFormView(timeSlot: timeSlot)
        }
        .sheet(isPresented: $isPresentingNewToDo) {
            ToDoFormView(timeSlot: timeSlot, item: nil)
        }
        .sheet(item: $editingToDoItem) { item in
            ToDoFormView(timeSlot: timeSlot, item: item)
        }
    }
}

struct ToDoRowView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var item: ToDoItem

    var body: some View {
        Button {
            item.isCompleted.toggle()
            modelContext.saveAndSync()
        } label: {
            HStack {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(item.isCompleted ? Theme.accent : Color.secondary)
                Text(item.title)
                    .strikethrough(item.isCompleted)
                    .foregroundStyle(item.isCompleted ? .secondary : .primary)
            }
        }
        .buttonStyle(.plain)
    }
}
