import Foundation

/// A source-specific music catalog/auth provider.
/// Implementations must be isolated to their own API and must not fall back
/// to another provider.
protocol MusicProvider: AnyObject, Sendable {
    var source: MusicSource { get }
    var displayName: String { get }

    func connectionState() async -> ProviderConnectionState
    func connect() async throws
    func disconnect() async throws

    func searchTracks(query: String, limit: Int) async throws -> [Track]
    func featuredTracks(limit: Int) async throws -> [Track]
    func recentlyPlayed(limit: Int) async throws -> [Track]
}

extension MusicProvider {
    var displayName: String { source.displayName }
}
