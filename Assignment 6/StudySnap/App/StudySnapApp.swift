
import SwiftUI
import SwiftData

@main
struct StudySnapApp: App {

    var body: some Scene {

        WindowGroup {
            ContentView()
        }
        .modelContainer(for: StudyNote.self)
    }
}
