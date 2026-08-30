import WidgetKit
import SwiftData

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> TimeSlotEntry {
        .placeholder
    }

    func getSnapshot(in context: Context, completion: @escaping (TimeSlotEntry) -> Void) {
        completion(makeEntry(timeSlots: fetchTimeSlots(), at: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TimeSlotEntry>) -> Void) {
        let timeSlots = fetchTimeSlots()
        let boundaries = TimeSlotResolver.upcomingBoundaries(
            for: timeSlots,
            from: .now,
            within: 60 * 60 * 24
        )
        let entries = boundaries.map { makeEntry(timeSlots: timeSlots, at: $0) }
        let refreshDate = (boundaries.last ?? .now).addingTimeInterval(60 * 60)
        completion(Timeline(entries: entries, policy: .after(refreshDate)))
    }

    private func fetchTimeSlots() -> [TimeSlot] {
        let context = ModelContext(SharedModelContainer.make())
        return (try? context.fetch(FetchDescriptor<TimeSlot>())) ?? []
    }

    private func makeEntry(timeSlots: [TimeSlot], at date: Date) -> TimeSlotEntry {
        let timeSlot = TimeSlotResolver.currentTimeSlot(in: timeSlots, at: date)
        let todos = (timeSlot?.todoItems ?? [])
            .sorted { $0.title < $1.title }
            .map { TimeSlotEntry.TodoSnapshot(id: $0.id, title: $0.title, isCompleted: $0.isCompleted) }
        return TimeSlotEntry(date: date, timeSlotTitle: timeSlot?.title, todos: todos)
    }
}
