import SwiftUI

@main
struct MasterCallBlockerApp: App {
    @StateObject private var viewModel = AppViewModel()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(viewModel)
                .preferredColorScheme(.dark)
        }
    }
}
