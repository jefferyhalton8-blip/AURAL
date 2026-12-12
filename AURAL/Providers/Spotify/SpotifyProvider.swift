import Foundation

/// Spotify catalog/auth provider.
///
/// Notes based on official Spotify iOS docs (reviewed during implementation):
/// - Spotify iOS SDK/App Remote controls playback through the Spotify app installed on-device.
/// - A Spotify Premium account is required for on-demand playback; capabilities vary by account.
/// - The SDK requires app registration (client ID + redirect URI) and user authorization.
/// - Full playback cannot be validated in this environment; this implementation keeps auth/config
///   real and makes unsupported actions explicit.
actor SpotifyProvider: MusicProvider {
    nonisolated let source: MusicSource = .spotify

    private let authManager: any AuthenticationManaging
    private let http: HTTPClient
    private var cachedState: ProviderConnectionState = .disconnected

    init(authManager: any AuthenticationManaging = AuthenticationManager(), http: HTTPClient = HTTPClient()) {
        self.authManager = authManager
        self.http = http
    }

    func connectionState() async -> ProviderConnectionState {
        do {
            guard let tokens = try await authManager.storedTokens(for: .spotify) else {
                cachedState = .disconnected
                return cachedState
            }
            if tokens.isExpired {
                cachedState = .error("Spotify session expired. Reconnect to continue.")
                return cachedState
            }
            // If tokens exist, try to surface a real account name.
            if let profile = try? await fetchProfile(accessToken: tokens.accessToken) {
                cachedState = .connected(accountName: profile.display_name ?? profile.id)
            } else {
                cachedState = .connected(accountName: nil)
            }
            return cachedState
        } catch {
            cachedState = .error(error.localizedDescription)
            return cachedState
        }
    }

    func connect() async throws {
        cachedState = .connecting
        try await authManager.beginAuthentication(for: .spotify)
    }

    func disconnect() async throws {
        try await authManager.clearTokens(for: .spotify)
        cachedState = .disconnected
    }

    func searchTracks(query: String, limit: Int) async throws -> [Track] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        let token = try await requireAccessToken()

        var components = URLComponents(string: "https://api.spotify.com/v1/search")
        components?.queryItems = [
            URLQueryItem(name: "q", value: trimmed),
            URLQueryItem(name: "type", value: "track"),
            URLQueryItem(name: "limit", value: String(min(max(limit, 1), 50)))
        ]
        guard let url = components?.url else { throw URLError(.badURL) }

        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        let response: SpotifySearchResponse = try await http.getJSON(SpotifySearchResponse.self, request: request)
        return response.tracks?.items.map { $0.toTrack() } ?? []
    }

    func featuredTracks(limit: Int) async throws -> [Track] {
        // Spotify's browse endpoints change over time and require specific scopes/markets.
        // Use a safe, documented search-based discovery query so the app can show real
        // Spotify catalog results when authenticated, without inventing data.
        let token = try await requireAccessToken()
        var components = URLComponents(string: "https://api.spotify.com/v1/search")
        components?.queryItems = [
            URLQueryItem(name: "q", value: "year:2024"),
            URLQueryItem(name: "type", value: "track"),
            URLQueryItem(name: "limit", value: String(min(max(limit, 1), 20)))
        ]
        guard let url = components?.url else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        let response: SpotifySearchResponse = try await http.getJSON(SpotifySearchResponse.self, request: request)
        return response.tracks?.items.map { $0.toTrack() } ?? []
    }

    func recentlyPlayed(limit: Int) async throws -> [Track] {
        let token = try await requireAccessToken()
        var components = URLComponents(string: "https://api.spotify.com/v1/me/player/recently-played")
        components?.queryItems = [URLQueryItem(name: "limit", value: String(min(max(limit, 1), 50)))]
        guard let url = components?.url else { throw URLError(.badURL) }

        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        let response: SpotifyRecentlyPlayedResponse = try await http.getJSON(SpotifyRecentlyPlayedResponse.self, request: request)
        return response.items.map { $0.track.toTrack() }
    }

    private func requireAccessToken() async throws -> String {
        let config = await authManager.configuration(for: .spotify)
        guard config.isConfigured else {
            throw AuthError.missingConfiguration(provider: .spotify)
        }
        guard let tokens = try await authManager.storedTokens(for: .spotify), !tokens.accessToken.isEmpty else {
            throw APIError.unsupported("Connect Spotify to load your Spotify catalog.")
        }
        if tokens.isExpired {
            throw APIError.unsupported("Spotify session expired. Reconnect Spotify to continue.")
        }
        return tokens.accessToken
    }

    private func fetchProfile(accessToken: String) async throws -> SpotifyUserProfile {
        guard let url = URL(string: "https://api.spotify.com/v1/me") else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        return try await http.getJSON(SpotifyUserProfile.self, request: request)
    }
}
