import Foundation
import SwiftData

@Model
final class TimeSlot {
    var id: UUID
    var title: String
    var startTime: Date
    var endTime: Date

    @Relationship(deleteRule: .cascade, inverse: \ToDoItem.timeSlot)
    var todoItems: [ToDoItem] = []

    init(title: String, startTime: Date, endTime: Date) {
        self.id = UUID()
        self.title = title
        self.startTime = startTime
        self.endTime = endTime
    }
}
