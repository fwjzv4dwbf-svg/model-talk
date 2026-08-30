import SwiftUI
import SwiftData

@main
struct TimeSlotToDoApp: App {
    let modelContainer = SharedModelContainer.make()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(modelContainer)
    }
}
