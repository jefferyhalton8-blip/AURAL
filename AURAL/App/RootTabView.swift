import SwiftUI

struct RootTabView: View {
    @EnvironmentObject private var registry: ProviderRegistry
    @EnvironmentObject private var player: PlaybackCoordinator
    @State private var selectedTab: Tab = .home
    @State private var isNowPlayingPresented = false

    enum Tab: Hashable {
        case home
        case search
        case settings
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                HomeView(registry: registry, player: player, onOpenNowPlaying: { isNowPlayingPresented = true })
                    .tabItem { Label("Home", systemImage: "house.fill") }
                    .tag(Tab.home)

                SearchView(registry: registry, player: player)
                    .tabItem { Label("Search", systemImage: "magnifyingglass") }
                    .tag(Tab.search)

                SettingsView(registry: registry)
                    .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                    .tag(Tab.settings)
            }
            .tint(AURALTheme.accent)

            MiniPlayerView(player: player, onOpenNowPlaying: { isNowPlayingPresented = true })
                .padding(.bottom, 58)
        }
        .sheet(isPresented: $isNowPlayingPresented) {
            NowPlayingView(player: player)
                .presentationDragIndicator(.visible)
                .presentationBackground(AURALTheme.background)
        }
        .preferredColorScheme(.dark)
    }
}
