import SwiftData
import SwiftUI

@main
struct CatchKeeperApp: App {
    var body: some Scene {
        WindowGroup {
            RootTabView()
                .modelContainer(for: [Catch.self, Spot.self, Species.self])
                .preferredColorScheme(.dark)
                .tint(Theme.gold)
        }
    }
}
