import Combine
import Foundation

/// Central registry that owns provider instances and resolves the active provider.
/// The UI/ViewModels depend on this registry, not concrete providers.
@MainActor
final class ProviderRegistry: ObservableObject {
    @Published private(set) var activeSource: MusicSource {
        didSet { UserDefaults.standard.set(activeSource.rawValue, forKey: Self.selectedSourceKey) }
    }

    let spotify: any MusicProvider
    let soundCloud: any MusicProvider

    private static let selectedSourceKey = "aural.selectedSource"

    init(
        spotify: any MusicProvider = SpotifyProvider(),
        soundCloud: any MusicProvider = SoundCloudProvider(),
        defaultSource: MusicSource? = nil
    ) {
        self.spotify = spotify
        self.soundCloud = soundCloud

        if let defaultSource {
            self.activeSource = defaultSource
        } else if let raw = UserDefaults.standard.string(forKey: Self.selectedSourceKey),
                  let stored = MusicSource(rawValue: raw) {
            self.activeSource = stored
        } else {
            self.activeSource = .spotify
        }
    }

    var activeProvider: any MusicProvider {
        provider(for: activeSource)
    }

    func provider(for source: MusicSource) -> any MusicProvider {
        switch source {
        case .spotify: spotify
        case .soundCloud: soundCloud
        }
    }

    func setActiveSource(_ source: MusicSource) {
        activeSource = source
    }
}

