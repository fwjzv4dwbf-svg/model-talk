import SwiftUI
import SwiftData

@main
struct TimeSlotToDoApp: App {
    let modelContainer = SharedModelContainer.make()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .tint(Theme.accent)
                .preferredColorScheme(.dark)
        }
        .modelContainer(modelContainer)
    }
}
