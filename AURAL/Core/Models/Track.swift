import Foundation

/// A provider-agnostic track model used by the UI and playback layers.
/// Provider-specific identifiers are preserved so playback and deep links
/// can be routed to the correct source without leaking provider types into views.
struct Track: Identifiable, Hashable, Codable, Sendable {
    let id: String
    let source: MusicSource
    let title: String
    let artistName: String
    let artworkURL: URL?
    let duration: TimeInterval?
    let playbackURI: String?
    let externalURL: URL?
    let isPlayable: Bool
    let previewURL: URL?

    init(
        id: String,
        source: MusicSource,
        title: String,
        artistName: String,
        artworkURL: URL? = nil,
        duration: TimeInterval? = nil,
        playbackURI: String? = nil,
        externalURL: URL? = nil,
        isPlayable: Bool = true,
        previewURL: URL? = nil
    ) {
        self.id = id
        self.source = source
        self.title = title
        self.artistName = artistName
        self.artworkURL = artworkURL
        self.duration = duration
        self.playbackURI = playbackURI
        self.externalURL = externalURL
        self.isPlayable = isPlayable
        self.previewURL = previewURL
    }

    var durationLabel: String {
        guard let duration else { return "--:--" }
        let totalSeconds = max(0, Int(duration.rounded()))
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
