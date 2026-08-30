import SwiftUI
import SwiftData

@main
struct TimeSlotToDoApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [TimeSlot.self, ToDoItem.self])
    }
}
