import AVFoundation
import Combine
import Foundation

/// Coordinates playback across providers.
///
/// Spotify: official on-demand/control playback requires the Spotify app + Spotify iOS SDK
/// (App Remote) and an authorized Premium-capable session. This project exposes that boundary
/// explicitly; it does not claim local Spotify audio playback without the SDK/device setup.
/// SoundCloud: can play direct/preview stream URLs when available via AVPlayer. Full SoundCloud
/// stream resolution (transcoding endpoint selection) requires API credentials and should be
/// completed against real API responses.
@MainActor
final class PlaybackCoordinator: ObservableObject {
    @Published private(set) var state: PlaybackState = .idle
    @Published private(set) var lastError: String?

    private let recentStore: RecentTracksStore
    private var player: AVPlayer?
    private var timeObserver: Any?
    private var endObserver: NSObjectProtocol?
    private var queue: [Track] = []

    init(recentStore: RecentTracksStore = RecentTracksStore()) {
        self.recentStore = recentStore
    }

    func play(_ track: Track, queue: [Track] = []) async {
        lastError = nil
        self.queue = queue

        switch track.source {
        case .spotify:
            // Honest boundary: Spotify playback is not faked.
            stopInternalPlayer()
            state = PlaybackState(
                currentTrack: track,
                isPlaying: false,
                position: 0,
                duration: track.duration ?? 0,
                canSeek: false,
                canSkipNext: !queue.isEmpty,
                canSkipPrevious: !queue.isEmpty,
                canToggleShuffle: false,
                canToggleRepeat: false
            )
            lastError = "Spotify playback requires the official Spotify iOS SDK/App Remote, the Spotify app installed, and an authorized account on a real device. This build does not simulate Spotify playback."
            await recentStore.record(track)

        case .soundCloud:
            guard let url = track.previewURL else {
                stopInternalPlayer()
                state = PlaybackState(
                    currentTrack: track,
                    isPlaying: false,
                    position: 0,
                    duration: track.duration ?? 0,
                    canSeek: false,
                    canSkipNext: !queue.isEmpty,
                    canSkipPrevious: !queue.isEmpty
                )
                lastError = "This SoundCloud track does not expose a direct playable stream URL in the current app session. Full SoundCloud streaming requires resolving an authorized transcoding/stream URL via the SoundCloud API."
                await recentStore.record(track)
                return
            }
            playURL(url, for: track)
            await recentStore.record(track)
        }
    }

    func togglePlayPause() async {
        guard state.currentTrack != nil else { return }
        if state.isPlaying {
            player?.pause()
            state.isPlaying = false
        } else {
            if player != nil {
                player?.play()
                state.isPlaying = true
            } else if let track = state.currentTrack {
                await play(track, queue: queue)
            }
        }
    }

    func skipNext() async {
        guard let current = state.currentTrack,
              let index = queue.firstIndex(where: { $0.id == current.id && $0.source == current.source }) else {
            lastError = "No next track in the current queue."
            return
        }
        let nextIndex = index + 1
        guard queue.indices.contains(nextIndex) else {
            lastError = "You're at the end of the current list."
            return
        }
        await play(queue[nextIndex], queue: queue)
    }

    func skipPrevious() async {
        if state.position > 3 {
            await seek(to: 0)
            return
        }
        guard let current = state.currentTrack,
              let index = queue.firstIndex(where: { $0.id == current.id && $0.source == current.source }) else {
            await seek(to: 0)
            return
        }
        let prevIndex = index - 1
        guard queue.indices.contains(prevIndex) else {
            await seek(to: 0)
            return
        }
        await play(queue[prevIndex], queue: queue)
    }

    func seek(to position: TimeInterval) async {
        guard let player else { return }
        let clamped = min(max(position, 0), state.duration > 0 ? state.duration : position)
        await player.seek(to: CMTime(seconds: clamped, preferredTimescale: 600))
        state.position = clamped
    }

    func toggleShuffle() {
        guard state.canToggleShuffle else { return }
        state.isShuffleEnabled.toggle()
        if state.isShuffleEnabled {
            queue.shuffle()
        }
    }

    func cycleRepeatMode() {
        guard state.canToggleRepeat else { return }
        state.repeatMode.cycle()
    }

    func clearError() {
        lastError = nil
    }

    private func playURL(_ url: URL, for track: Track) {
        stopInternalPlayer()
        let item = AVPlayerItem(url: url)
        let player = AVPlayer(playerItem: item)
        self.player = player

        state = PlaybackState(
            currentTrack: track,
            isPlaying: true,
            position: 0,
            duration: track.duration ?? CMTimeGetSeconds(item.asset.duration).finiteOrZero,
            canSeek: true,
            canSkipNext: queue.count > 1,
            canSkipPrevious: queue.count > 1,
            canToggleShuffle: true,
            canToggleRepeat: true
        )

        let interval = CMTime(seconds: 0.25, preferredTimescale: 600)
        timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            guard let self else { return }
            Task { @MainActor in
                self.state.position = CMTimeGetSeconds(time).finiteOrZero
                let itemDuration = CMTimeGetSeconds(item.duration).finiteOrZero
                if itemDuration > 0 { self.state.duration = itemDuration }
            }
        }

        endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                await self.handlePlaybackEnded()
            }
        }

        player.play()
    }

    private func handlePlaybackEnded() async {
        switch state.repeatMode {
        case .one:
            await seek(to: 0)
            player?.play()
            state.isPlaying = true
        case .off, .all:
            if let current = state.currentTrack,
               let index = queue.firstIndex(where: { $0.id == current.id && $0.source == current.source }) {
                let next = index + 1
                if queue.indices.contains(next) {
                    await play(queue[next], queue: queue)
                    return
                } else if state.repeatMode == .all, let first = queue.first {
                    await play(first, queue: queue)
                    return
                }
            }
            state.isPlaying = false
            state.position = 0
        }
    }

    private func stopInternalPlayer() {
        if let timeObserver { player?.removeTimeObserver(timeObserver) }
        if let endObserver { NotificationCenter.default.removeObserver(endObserver) }
        timeObserver = nil
        endObserver = nil
        player?.pause()
        player = nil
    }
}

private extension Double {
    var finiteOrZero: Double { isFinite ? self : 0 }
}

