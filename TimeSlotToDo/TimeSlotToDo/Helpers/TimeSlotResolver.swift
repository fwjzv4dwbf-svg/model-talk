import Foundation

final class TimeSlotResolver {

    static func currentTimeSlot(
        in timeSlots: [TimeSlot],
        at date: Date = .now,
        calendar: Calendar = .current
    ) -> TimeSlot? {
        timeSlots.first { contains(date, in: $0, calendar: calendar) }
    }

    static func currentToDoItems(
        in timeSlots: [TimeSlot],
        at date: Date = .now,
        calendar: Calendar = .current
    ) -> [ToDoItem] {
        currentTimeSlot(in: timeSlots, at: date, calendar: calendar)?.todoItems ?? []
    }

    /// Time-of-day comparison only (hour/minute); the date component of
    /// startTime/endTime/date is irrelevant. Supports slots that cross
    /// midnight, e.g. startTime 22:00 / endTime 06:00 for "夜のタスク".
    static func contains(_ date: Date, in timeSlot: TimeSlot, calendar: Calendar = .current) -> Bool {
        let target = minutesSinceMidnight(date, calendar: calendar)
        let start = minutesSinceMidnight(timeSlot.startTime, calendar: calendar)
        let end = minutesSinceMidnight(timeSlot.endTime, calendar: calendar)

        guard start != end else { return false }

        if start < end {
            return target >= start && target < end
        } else {
            return target >= start || target < end
        }
    }

    private static func minutesSinceMidnight(_ date: Date, calendar: Calendar) -> Int {
        let components = calendar.dateComponents([.hour, .minute], from: date)
        return (components.hour ?? 0) * 60 + (components.minute ?? 0)
    }
}
