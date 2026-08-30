import Foundation
import SwiftData

@Model
final class ToDoItem {
    var id: UUID
    var title: String
    var isCompleted: Bool
    var timeSlot: TimeSlot?

    init(title: String, isCompleted: Bool = false, timeSlot: TimeSlot? = nil) {
        self.id = UUID()
        self.title = title
        self.isCompleted = isCompleted
        self.timeSlot = timeSlot
    }
}
