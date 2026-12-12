import SwiftUI

@main
struct AURALApp: App {
    @StateObject private var registry: ProviderRegistry
    @StateObject private var player: PlaybackCoordinator

    init() {
        let registry = ProviderRegistry()
        _registry = StateObject(wrappedValue: registry)
        _player = StateObject(wrappedValue: PlaybackCoordinator())
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(registry)
                .environmentObject(player)
                .tint(AURALTheme.accent)
        }
    }
}
