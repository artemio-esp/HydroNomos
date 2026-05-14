import SwiftUI

@main
struct HydroNomosApp: App {
    @AppStorage("hasSeenWelcome") private var hasSeenWelcome: Bool = false

    var body: some Scene {
        WindowGroup {
            Group {
                if hasSeenWelcome {
                    ContentView()
                        .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .opacity))
                } else {
                    WelcomeView(hasSeenWelcome: $hasSeenWelcome)
                }
            }
            .preferredColorScheme(.light)
        }
    }
}
