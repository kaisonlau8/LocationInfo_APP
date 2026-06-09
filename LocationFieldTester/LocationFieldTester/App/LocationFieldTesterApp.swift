import SwiftUI

@main
struct LocationFieldTesterApp: App {
    @State private var coordinator = AppCoordinator()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(coordinator.store)
                .environment(coordinator)
                .onAppear {
                    coordinator.bootstrap()
                }
        }
    }
}
