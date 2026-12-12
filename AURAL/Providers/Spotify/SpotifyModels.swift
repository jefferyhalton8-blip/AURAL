import Foundation

struct SpotifySearchResponse: Decodable {
    let tracks: SpotifyTrackPage?
}

struct SpotifyTrackPage: Decodable {
    let items: [SpotifyTrack]
}

struct SpotifyRecentlyPlayedResponse: Decodable {
    let items: [SpotifyPlayHistoryItem]
}

struct SpotifyPlayHistoryItem: Decodable {
    let track: SpotifyTrack
}

struct SpotifyFeaturedPlaylistsResponse: Decodable {
    let playlists: SpotifyPlaylistPage?
}

struct SpotifyPlaylistPage: Decodable {
    let items: [SpotifyPlaylist]
}

struct SpotifyPlaylist: Decodable {
    let name: String
    let external_urls: [String: String]?
}

struct SpotifyTrack: Decodable {
    let id: String
    let name: String
    let uri: String?
    let duration_ms: Int?
    let external_urls: [String: String]?
    let preview_url: String?
    let is_playable: Bool?
    let artists: [SpotifyArtist]
    let album: SpotifyAlbum

    func toTrack() -> Track {
        Track(
            id: "spotify:\(id)",
            source: .spotify,
            title: name,
            artistName: artists.map(\.name).joined(separator: ", "),
            artworkURL: album.images.first.flatMap { URL(string: $0.url) },
            duration: duration_ms.map { TimeInterval($0) / 1000.0 },
            playbackURI: uri ?? "spotify:track:\(id)",
            externalURL: external_urls?["spotify"].flatMap(URL.init(string:)),
            isPlayable: is_playable ?? true,
            previewURL: preview_url.flatMap(URL.init(string:))
        )
    }
}

struct SpotifyArtist: Decodable {
    let name: String
}

struct SpotifyAlbum: Decodable {
    let images: [SpotifyImage]
}

struct SpotifyImage: Decodable {
    let url: String
    let width: Int?
    let height: Int?
}

struct SpotifyUserProfile: Decodable {
    let display_name: String?
    let id: String
}
