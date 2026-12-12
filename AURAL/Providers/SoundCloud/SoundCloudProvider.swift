import Foundation

/// SoundCloud catalog provider.
///
/// Notes based on official SoundCloud developer docs (reviewed during implementation):
/// - API access requires a registered app (client_id/client_secret) and OAuth flows.
/// - Public search/stream endpoints can be used with an access token; user actions need user auth.
/// - Streaming uses track stream/transcoding endpoints and may be blocked/preview-only by track policy.
/// - The API has rate limits and streaming-specific limits; do not hardcode secrets or scrape.
actor SoundCloudProvider: MusicProvider {
    nonisolated let source: MusicSource = .soundCloud

    private let authManager: any AuthenticationManaging
    private let http: HTTPClient
    private var cachedState: ProviderConnectionState = .disconnected

    init(authManager: any AuthenticationManaging = AuthenticationManager(), http: HTTPClient = HTTPClient()) {
        self.authManager = authManager
        self.http = http
    }

    func connectionState() async -> ProviderConnectionState {
        do {
            guard let tokens = try await authManager.storedTokens(for: .soundCloud) else {
                cachedState = .disconnected
                return cachedState
            }
            if tokens.isExpired {
                cachedState = .error("SoundCloud session expired. Reconnect to continue.")
                return cachedState
            }
            if let me = try? await fetchMe(accessToken: tokens.accessToken) {
                cachedState = .connected(accountName: me.username)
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
        try await authManager.beginAuthentication(for: .soundCloud)
    }

    func disconnect() async throws {
        try await authManager.clearTokens(for: .soundCloud)
        cachedState = .disconnected
    }

    func searchTracks(query: String, limit: Int) async throws -> [Track] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        let token = try await requireAccessToken()

        var components = URLComponents(string: "https://api.soundcloud.com/tracks")
        components?.queryItems = [
            URLQueryItem(name: "q", value: trimmed),
            URLQueryItem(name: "limit", value: String(min(max(limit, 1), 50))),
            URLQueryItem(name: "access", value: "playable"),
            URLQueryItem(name: "linked_partitioning", value: "false")
        ]
        guard let url = components?.url else { throw URLError(.badURL) }

        var request = URLRequest(url: url)
        request.setValue("OAuth \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json; charset=utf-8", forHTTPHeaderField: "Accept")
        let tracks: [SoundCloudTrack] = try await http.getJSON([SoundCloudTrack].self, request: request)
        return tracks.map { $0.toTrack() }
    }

    func featuredTracks(limit: Int) async throws -> [Track] {
        // SoundCloud charts/editorial endpoints are not a stable public API surface in the
        // same way as app-specific feeds; use a real search against the SoundCloud catalog
        // with an explicit query rather than fabricating "recommended" tracks.
        try await searchTracks(query: "electronic", limit: limit)
    }

    func recentlyPlayed(limit: Int) async throws -> [Track] {
        // SoundCloud's listening history is not exposed as a simple public "recently played"
        // endpoint for this app's current scope. Return an empty list and let the UI explain
        // the state honestly.
        _ = limit
        _ = try await requireAccessToken()
        return []
    }

    private func requireAccessToken() async throws -> String {
        let config = await authManager.configuration(for: .soundCloud)
        guard config.isConfigured else {
            throw AuthError.missingConfiguration(provider: .soundCloud)
        }
        guard let tokens = try await authManager.storedTokens(for: .soundCloud), !tokens.accessToken.isEmpty else {
            throw APIError.unsupported("Connect SoundCloud to load your SoundCloud catalog.")
        }
        if tokens.isExpired {
            throw APIError.unsupported("SoundCloud session expired. Reconnect SoundCloud to continue.")
        }
        return tokens.accessToken
    }

    private func fetchMe(accessToken: String) async throws -> SoundCloudMe {
        guard let url = URL(string: "https://api.soundcloud.com/me") else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.setValue("OAuth \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json; charset=utf-8", forHTTPHeaderField: "Accept")
        return try await http.getJSON(SoundCloudMe.self, request: request)
    }
}
