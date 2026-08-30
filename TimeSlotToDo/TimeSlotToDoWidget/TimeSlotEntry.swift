import WidgetKit
import Foundation

struct TimeSlotEntry: TimelineEntry {
    let date: Date
    let timeSlotTitle: String?
    let todos: [TodoSnapshot]

    struct TodoSnapshot: Identifiable {
        let id: UUID
        let title: String
        let isCompleted: Bool
    }

    static let placeholder = TimeSlotEntry(
        date: .now,
        timeSlotTitle: "午前ワーク",
        todos: [
            TodoSnapshot(id: UUID(), title: "サンプルタスク", isCompleted: false),
            TodoSnapshot(id: UUID(), title: "完了済みタスク", isCompleted: true),
        ]
    )
}
