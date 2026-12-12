import Foundation

/// Source-specific playback control surface.
/// `supportsRemotePlayback` indicates whether the provider can control playback
/// on-device (or via an official SDK remote) for the current session.
protocol PlaybackControlling: AnyObject, Sendable {
    var source: MusicSource { get }
    var supportsRemotePlayback: Bool { get }

    func play(track: Track) async throws
    func pause() async throws
    func resume() async throws
    func skipNext() async throws
    func skipPrevious() async throws
    func seek(to position: TimeInterval) async throws
    func setShuffle(enabled: Bool) async throws
    func setRepeatMode(_ mode: RepeatMode) async throws
    func playbackState() async -> PlaybackState
}
