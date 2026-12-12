import Combine
import Foundation

@MainActor
final class HomeViewModel: ObservableObject {
    @Published private(set) var recentTracks: [Track] = []
    @Published private(set) var recommendations: [Track] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private let registry: ProviderRegistry
    private let recentStore: RecentTracksStore

    init(registry: ProviderRegistry, recentStore: RecentTracksStore = RecentTracksStore()) {
        self.registry = registry
        self.recentStore = recentStore
    }

    var selectedSource: MusicSource { registry.activeSource }

    func selectSource(_ source: MusicSource) {
        guard source != registry.activeSource else { return }
        registry.setActiveSource(source)
        Task { await load() }
    }

    func load() async {
        isLoading = true
        errorMessage = nil
        let source = registry.activeSource
        let provider = registry.activeProvider

        let localRecent = await recentStore.load().filter { $0.source == source }
        recentTracks = localRecent

        do {
            // Prefer provider-side "recently played" when available (e.g. Spotify), but keep
            // results strictly for the active source.
            let providerRecent = try await provider.recentlyPlayed(limit: 10).filter { $0.source == source }
            if !providerRecent.isEmpty {
                recentTracks = providerRecent
            }

            let featured = try await provider.featuredTracks(limit: 12).filter { $0.source == source }
            recommendations = featured
        } catch {
            recommendations = []
            errorMessage = Self.userFacingMessage(for: error, source: source)
        }

        isLoading = false
    }

    static func userFacingMessage(for error: Error, source: MusicSource) -> String {
        if let authError = error as? AuthError {
            return authError.localizedDescription
        }
        if let apiError = error as? APIError, let description = apiError.errorDescription {
            return description
        }
        return "Couldn't load \(source.displayName) content. \(error.localizedDescription)"
    }
}

