import XCTest
@testable import AURAL

@MainActor
final class SearchViewModelTests: XCTestCase {
    func testSourceSwitchClearsStaleResults() async {
        let spotify = MockProvider(source: .spotify, tracks: [Track(id: "s1", source: .spotify, title: "Spotify Song", artistName: "A")])
        let soundCloud = MockProvider(source: .soundCloud, tracks: [Track(id: "c1", source: .soundCloud, title: "SC Song", artistName: "B")])
        let registry = ProviderRegistry(spotify: spotify, soundCloud: soundCloud, defaultSource: .spotify)
        let viewModel = SearchViewModel(registry: registry)

        viewModel.query = "test"
        // Allow debounce + async task to complete.
        try? await Task.sleep(for: .milliseconds(450))

        XCTAssertEqual(viewModel.results.map(\.source), [.spotify])

        viewModel.selectSource(.soundCloud)
        XCTAssertTrue(viewModel.results.isEmpty)
        XCTAssertEqual(registry.activeSource, .soundCloud)
    }
}

actor MockProvider: MusicProvider {
    nonisolated let source: MusicSource
    private let tracks: [Track]

    init(source: MusicSource, tracks: [Track]) {
        self.source = source
        self.tracks = tracks
    }

    func connectionState() async -> ProviderConnectionState { .connected(accountName: "Test") }
    func connect() async throws {}
    func disconnect() async throws {}
    func searchTracks(query: String, limit: Int) async throws -> [Track] { tracks.filter { $0.source == source } }
    func featuredTracks(limit: Int) async throws -> [Track] { tracks }
    func recentlyPlayed(limit: Int) async throws -> [Track] { [] }
}
