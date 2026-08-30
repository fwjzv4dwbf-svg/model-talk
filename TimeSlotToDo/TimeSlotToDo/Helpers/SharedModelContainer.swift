import Foundation
import SwiftData

enum SharedModelContainer {
    /// Opens the SwiftData store inside the shared App Group container so the
    /// main app and the widget extension read/write the same data.
    static func make() -> ModelContainer {
        let schema = Schema([TimeSlot.self, ToDoItem.self])
        let configuration = ModelConfiguration(
            schema: schema,
            groupContainer: .identifier(AppGroup.identifier)
        )
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Failed to create shared ModelContainer: \(error)")
        }
    }
}
