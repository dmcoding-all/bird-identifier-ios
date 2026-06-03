import SwiftUI
import SwiftData

@main
struct BirdIdentifierApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [IdentificationResult.self])
    }
}
