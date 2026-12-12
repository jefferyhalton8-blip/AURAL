import SwiftUI

struct HomeView: View {
    @ObservedObject var registry: ProviderRegistry
    @StateObject private var viewModel: HomeViewModel
    @ObservedObject var player: PlaybackCoordinator
    let onOpenNowPlaying: () -> Void

    init(registry: ProviderRegistry, player: PlaybackCoordinator, onOpenNowPlaying: @escaping () -> Void) {
        self.registry = registry
        _viewModel = StateObject(wrappedValue: HomeViewModel(registry: registry))
        self.player = player
        self.onOpenNowPlaying = onOpenNowPlaying
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header

                SourcePicker(selection: bindingSource)

                sectionTitle("Recently played", subtitle: "From your \(registry.activeSource.displayName) session")

                if viewModel.recentTracks.isEmpty && !viewModel.isLoading {
                    EmptyStateView(
                        title: "No recent plays yet",
                        message: "Tracks you play from \(registry.activeSource.displayName) will appear here.",
                        systemImage: "clock.arrow.circlepath"
                    )
                } else {
                    trackList(viewModel.recentTracks)
                }

                sectionTitle("Recommended for you", subtitle: "Real catalog results from \(registry.activeSource.displayName)")

                if viewModel.isLoading {
                    ProgressView("Loading \(registry.activeSource.displayName)...")
                        .tint(AURALTheme.accent)
                        .foregroundStyle(AURALTheme.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 8)
                } else if let error = viewModel.errorMessage {
                    EmptyStateView(
                        title: "Couldn't load \(registry.activeSource.displayName)",
                        message: error,
                        systemImage: "exclamationmark.triangle",
                        actionTitle: "Try again",
                        action: { Task { await viewModel.load() } }
                    )
                } else if viewModel.recommendations.isEmpty {
                    EmptyStateView(
                        title: "No recommendations available",
                        message: "Connect \(registry.activeSource.displayName) or try again to load catalog results.",
                        systemImage: "sparkles",
                        actionTitle: "Reload",
                        action: { Task { await viewModel.load() } }
                    )
                } else {
                    trackList(viewModel.recommendations)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 120)
        }
        .background(AURALTheme.background)
        .task { await viewModel.load() }
        .refreshable { await viewModel.load() }
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text("AURAL")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(AURALTheme.textPrimary)
                    .tracking(1.2)
                Text("One player. Two worlds.")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(AURALTheme.textSecondary)
            }
            Spacer()
            Button(action: onOpenNowPlaying) {
                Image(systemName: "waveform.circle.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(AURALTheme.accent)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Open Now Playing")
        }
    }

    private func sectionTitle(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(AURALTheme.textPrimary)
            Text(subtitle)
                .font(.system(size: 14))
                .foregroundStyle(AURALTheme.textSecondary)
        }
    }

    private func trackList(_ tracks: [Track]) -> some View {
        VStack(spacing: 10) {
            ForEach(tracks) { track in
                TrackRowView(
                    track: track,
                    isActive: player.state.currentTrack?.id == track.id && player.state.currentTrack?.source == track.source
                ) {
                    Task { await player.play(track, queue: tracks) }
                }
            }
        }
    }

    private var bindingSource: Binding<MusicSource> {
        Binding(
            get: { registry.activeSource },
            set: { viewModel.selectSource($0) }
        )
    }
}
