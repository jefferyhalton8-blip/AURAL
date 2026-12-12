import Foundation

/// The active music catalog source. The selection is app-wide and controls
/// which provider backs Home, Search, and playback.
enum MusicSource: String, CaseIterable, Codable, Identifiable, Sendable {
    case spotify
    case soundCloud

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .spotify: "Spotify"
        case .soundCloud: "SoundCloud"
        }
    }

    var systemImage: String {
        switch self {
        case .spotify: "waveform"
        case .soundCloud: "cloud.fill"
        }
    }
}
