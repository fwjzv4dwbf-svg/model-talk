import SwiftData
import WidgetKit

extension ModelContext {
    /// Flushes pending changes to the shared store, then asks WidgetKit to
    /// rebuild the widget's timeline and reschedules local notifications -
    /// so edits made in the app are reflected everywhere right away.
    func saveAndSync() {
        do {
            try save()
        } catch {
            print("Failed to save model context: \(error)")
        }
        WidgetCenter.shared.reloadAllTimelines()

        let timeSlots = (try? fetch(FetchDescriptor<TimeSlot>())) ?? []
        NotificationScheduler.rescheduleAll(for: timeSlots)
    }
}
