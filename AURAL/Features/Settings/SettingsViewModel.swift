import Combine
import Foundation

@MainActor
final class SettingsViewModel: ObservableObject {
    @Published private(set) var spotifyState: ProviderConnectionState = .disconnected
    @Published private(set) var soundCloudState: ProviderConnectionState = .disconnected
    @Published private(set) var isWorkingSource: MusicSource?
    @Published var bannerMessage: String?

    private let registry: ProviderRegistry

    init(registry: ProviderRegistry) {
        self.registry = registry
    }

    func load() async {
        async let spotify = registry.spotify.connectionState()
        async let soundCloud = registry.soundCloud.connectionState()
        spotifyState = await spotify
        soundCloudState = await soundCloud
    }

    func connect(_ source: MusicSource) async {
        isWorkingSource = source
        bannerMessage = nil
        do {
            try await registry.provider(for: source).connect()
            await load()
        } catch {
            bannerMessage = error.localizedDescription
            await load()
        }
        isWorkingSource = nil
    }

    func disconnect(_ source: MusicSource) async {
        isWorkingSource = source
        bannerMessage = nil
        do {
            try await registry.provider(for: source).disconnect()
            await load()
        } catch {
            bannerMessage = error.localizedDescription
            await load()
        }
        isWorkingSource = nil
    }

    func state(for source: MusicSource) -> ProviderConnectionState {
        switch source {
        case .spotify: spotifyState
        case .soundCloud: soundCloudState
        }
    }
}

