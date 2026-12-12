import Foundation

/// Reads provider configuration from Info.plist keys injected via build settings/xcconfig.
/// Secrets must not be committed. Use xcconfig or CI secrets to populate these values.
struct ProviderConfigurationLoader: Sendable {
    private let spotifyClientID: String
    private let spotifyRedirectURI: String
    private let soundCloudClientID: String
    private let soundCloudRedirectURI: String

    init(bundle: Bundle = .main) {
        func value(_ key: String) -> String {
            (bundle.object(forInfoDictionaryKey: key) as? String ?? "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }

        spotifyClientID = value("SPOTIFY_CLIENT_ID")
        spotifyRedirectURI = value("SPOTIFY_REDIRECT_URI")
        soundCloudClientID = value("SOUNDCLOUD_CLIENT_ID")
        soundCloudRedirectURI = value("SOUNDCLOUD_REDIRECT_URI")
    }

    func spotifyConfiguration() -> ProviderAuthConfiguration {
        ProviderAuthConfiguration(
            clientID: spotifyClientID,
            redirectURI: spotifyRedirectURI,
            scopes: [
                "app-remote-control",
                "user-read-private",
                "user-read-email",
                "user-read-recently-played",
                "playlist-read-private"
            ]
        )
    }

    func soundCloudConfiguration() -> ProviderAuthConfiguration {
        ProviderAuthConfiguration(
            clientID: soundCloudClientID,
            redirectURI: soundCloudRedirectURI,
            scopes: []
        )
    }
}
