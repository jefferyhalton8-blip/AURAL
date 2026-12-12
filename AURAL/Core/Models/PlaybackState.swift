import Foundation

enum RepeatMode: String, CaseIterable, Codable, Sendable {
    case off
    case all
    case one

    var symbolName: String {
        switch self {
        case .off: "repeat"
        case .all: "repeat"
        case .one: "repeat.1"
        }
    }

    mutating func cycle() {
        switch self {
        case .off: self = .all
        case .all: self = .one
        case .one: self = .off
        }
    }
}

struct PlaybackState: Equatable, Sendable {
    var currentTrack: Track?
    var isPlaying: Bool = false
    var position: TimeInterval = 0
    var duration: TimeInterval = 0
    var isShuffleEnabled: Bool = false
    var repeatMode: RepeatMode = .off
    var canSeek: Bool = true
    var canSkipNext: Bool = true
    var canSkipPrevious: Bool = true
    var canToggleShuffle: Bool = true
    var canToggleRepeat: Bool = true

    static let idle = PlaybackState()

    var progress: Double {
        guard duration > 0 else { return 0 }
        return min(max(position / duration, 0), 1)
    }
}
