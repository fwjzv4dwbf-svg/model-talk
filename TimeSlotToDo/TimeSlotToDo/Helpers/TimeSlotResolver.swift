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

    /// Every TimeSlot start time, projected onto `date`'s day and the following
    /// day, that falls strictly after `date` and within `interval` seconds of it.
    /// `date` itself is always included first, so a timeline built from these
    /// boundaries reflects the current state immediately, then switches exactly
    /// at each TimeSlot's start time.
    static func upcomingBoundaries(
        for timeSlots: [TimeSlot],
        from date: Date,
        within interval: TimeInterval,
        calendar: Calendar = .current
    ) -> [Date] {
        let startOfDay = calendar.startOfDay(for: date)
        let horizon = date.addingTimeInterval(interval)
        var boundaries: Set<Date> = [date]

        for timeSlot in timeSlots {
            let components = calendar.dateComponents([.hour, .minute], from: timeSlot.startTime)
            for dayOffset in 0...1 {
                guard
                    let day = calendar.date(byAdding: .day, value: dayOffset, to: startOfDay),
                    let boundary = calendar.date(
                        bySettingHour: components.hour ?? 0,
                        minute: components.minute ?? 0,
                        second: 0,
                        of: day
                    ),
                    boundary > date,
                    boundary <= horizon
                else { continue }
                boundaries.insert(boundary)
            }
        }

        return boundaries.sorted()
    }
}
