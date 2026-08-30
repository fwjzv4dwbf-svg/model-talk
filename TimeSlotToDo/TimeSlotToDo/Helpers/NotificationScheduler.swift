import Foundation
import UserNotifications

enum NotificationScheduler {

    static func requestAuthorizationIfNeeded() async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .notDetermined else { return }
        _ = try? await center.requestAuthorization(options: [.alert, .sound, .badge])
    }

    /// Clears every notification this app has scheduled and re-derives the
    /// full set from the current data, so start times and completion-aware
    /// reminders always match what's stored. Call this after every change to
    /// TimeSlots or ToDoItems.
    static func rescheduleAll(for timeSlots: [TimeSlot]) {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        for timeSlot in timeSlots {
            scheduleStartNotification(for: timeSlot, center: center)
            scheduleReminderNotificationIfNeeded(for: timeSlot, center: center)
        }
    }

    private static func scheduleStartNotification(for timeSlot: TimeSlot, center: UNUserNotificationCenter) {
        let content = UNMutableNotificationContent()
        content.title = "\(timeSlot.title) の時間です"
        content.body = "指定した時間帯が始まりました"
        content.sound = .default

        let trigger = calendarTrigger(at: timeSlot.startTime)
        let request = UNNotificationRequest(
            identifier: startIdentifier(for: timeSlot),
            content: content,
            trigger: trigger
        )
        center.add(request)
    }

    /// Only schedules when the TimeSlot currently has an incomplete ToDo, and
    /// is skipped otherwise - since rescheduleAll clears everything first,
    /// completing the last task in a slot naturally removes its reminder.
    private static func scheduleReminderNotificationIfNeeded(for timeSlot: TimeSlot, center: UNUserNotificationCenter) {
        guard timeSlot.todoItems.contains(where: { !$0.isCompleted }) else { return }
        guard let reminderTime = Calendar.current.date(byAdding: .minute, value: -30, to: timeSlot.endTime) else { return }

        let content = UNMutableNotificationContent()
        content.title = "\(timeSlot.title) がもうすぐ終了します"
        content.body = "未完了のタスクがあります"
        content.sound = .default

        let trigger = calendarTrigger(at: reminderTime)
        let request = UNNotificationRequest(
            identifier: reminderIdentifier(for: timeSlot),
            content: content,
            trigger: trigger
        )
        center.add(request)
    }

    private static func calendarTrigger(at date: Date) -> UNCalendarNotificationTrigger {
        let components = Calendar.current.dateComponents([.hour, .minute], from: date)
        return UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
    }

    private static func startIdentifier(for timeSlot: TimeSlot) -> String {
        "start-\(timeSlot.id.uuidString)"
    }

    private static func reminderIdentifier(for timeSlot: TimeSlot) -> String {
        "reminder-\(timeSlot.id.uuidString)"
    }
}
