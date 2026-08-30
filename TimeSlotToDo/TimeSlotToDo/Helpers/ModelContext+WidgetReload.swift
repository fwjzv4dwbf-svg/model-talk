import SwiftData
import WidgetKit

extension ModelContext {
    /// Flushes pending changes to the shared store and asks WidgetKit to
    /// rebuild the widget's timeline so edits made in the app show up on the
    /// home screen widget right away.
    func saveAndReloadWidgets() {
        do {
            try save()
        } catch {
            print("Failed to save model context: \(error)")
        }
        WidgetCenter.shared.reloadAllTimelines()
    }
}
