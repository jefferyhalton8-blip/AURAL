import Combine
import Foundation

@MainActor
final class PlayerViewModel: ObservableObject {
    private let coordinator: PlaybackCoordinator

    init(coordinator: PlaybackCoordinator) {
        self.coordinator = coordinator
    }

    var state: PlaybackState { coordinator.state }
    var errorMessage: String? { coordinator.lastError }

    func clearError() { coordinator.clearError() }

    func play(_ track: Track, queue: [Track]) {
        Task { await coordinator.play(track, queue: queue) }
    }

    func togglePlayPause() { Task { await coordinator.togglePlayPause() } }
    func next() { Task { await coordinator.skipNext() } }
    func previous() { Task { await coordinator.skipPrevious() } }
    func seek(to progress: Double) {
        let duration = coordinator.state.duration
        guard duration > 0 else { return }
        Task { await coordinator.seek(to: progress * duration) }
    }
    func toggleShuffle() { coordinator.toggleShuffle() }
    func cycleRepeat() { coordinator.cycleRepeatMode() }
}

