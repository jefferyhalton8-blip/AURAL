import Foundation

protocol AuthenticationManaging: Sendable {
    func configuration(for source: MusicSource) -> ProviderAuthConfiguration
    func storedTokens(for source: MusicSource) throws -> OAuthTokens?
    func storeTokens(_ tokens: OAuthTokens, for source: MusicSource) throws
    func clearTokens(for source: MusicSource) throws
    func beginAuthentication(for source: MusicSource) async throws
}

struct AuthenticationManager: AuthenticationManaging, Sendable {
    private let store: SecureStore
    private let configLoader: ProviderConfigurationLoader

    init(store: SecureStore = KeychainStore(), configLoader: ProviderConfigurationLoader = ProviderConfigurationLoader()) {
        self.store = store
        self.configLoader = configLoader
    }

    func configuration(for source: MusicSource) -> ProviderAuthConfiguration {
        switch source {
        case .spotify: configLoader.spotifyConfiguration()
        case .soundCloud: configLoader.soundCloudConfiguration()
        }
    }

    func storedTokens(for source: MusicSource) throws -> OAuthTokens? {
        guard let data = try store.load(for: tokenKey(for: source)) else { return nil }
        return try JSONDecoder().decode(OAuthTokens.self, from: data)
    }

    func storeTokens(_ tokens: OAuthTokens, for source: MusicSource) throws {
        let data = try JSONEncoder().encode(tokens)
        try store.save(data, for: tokenKey(for: source))
    }

    func clearTokens(for source: MusicSource) throws {
        try store.delete(for: tokenKey(for: source))
    }

    func beginAuthentication(for source: MusicSource) async throws {
        let config = configuration(for: source)
        guard config.isConfigured else {
            throw AuthError.missingConfiguration(provider: source)
        }

        // OAuth flows are provider-specific. This foundation keeps credentials out of source
        // and exposes the configuration/state needed by real SDK or PKCE implementations.
        // We intentionally do not fake a connected state.
        switch source {
        case .spotify:
            throw AuthError.notImplemented(
                "Spotify connection requires the official Spotify iOS SDK/App Remote setup and a real Spotify account. Add your Spotify client ID and redirect URI, then complete the SDK-backed auth flow on a Mac/iOS device."
            )
        case .soundCloud:
            throw AuthError.notImplemented(
                "SoundCloud connection requires a registered SoundCloud app and an OAuth PKCE flow. Add your SoundCloud client ID and redirect URI, then complete the OAuth flow on a Mac/iOS device."
            )
        }
    }

    private func tokenKey(for source: MusicSource) -> String {
        "auth.tokens.\(source.rawValue)"
    }
}
