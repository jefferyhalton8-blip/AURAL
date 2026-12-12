import SwiftUI

struct NowPlayingView: View {
    @ObservedObject var player: PlaybackCoordinator
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            AURALTheme.background.ignoresSafeArea()

            if let track = player.state.currentTrack {
                VStack(spacing: 0) {
                    topBar

                    ScrollView {
                        VStack(spacing: 24) {
                            ArtworkView(url: track.artworkURL, cornerRadius: 28)
                                .aspectRatio(1, contentMode: .fit)
                                .frame(maxWidth: 360)
                                .shadow(color: AURALTheme.accent.opacity(0.25), radius: 30, y: 16)
                                .padding(.top, 20)

                            VStack(spacing: 8) {
                                Text(track.title)
                                    .font(.system(size: 30, weight: .bold))
                                    .foregroundStyle(AURALTheme.textPrimary)
                                    .multilineTextAlignment(.center)

                                Text(track.artistName)
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundStyle(AURALTheme.textSecondary)
                                    .multilineTextAlignment(.center)

                                SourceBadge(source: track.source)
                                    .padding(.top, 6)
                            }
                            .padding(.horizontal, 8)

                            progressSection
                            controls

                            if let error = player.lastError {
                                Text(error)
                                    .font(.system(size: 13))
                                    .foregroundStyle(AURALTheme.textSecondary)
                                    .padding(14)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(AURALTheme.elevated)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 40)
                    }
                }
            } else {
                EmptyStateView(
                    title: "Nothing playing",
                    message: "Choose a track from Home or Search to start listening.",
                    systemImage: "play.circle"
                )
                .padding(24)
            }
        }
    }

    private var topBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.down")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(AURALTheme.textPrimary)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            Spacer()
            Text("Now Playing")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(AURALTheme.textSecondary)
            Spacer()
            Color.clear.frame(width: 44, height: 44)
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
    }

    private var progressSection: some View {
        VStack(spacing: 10) {
            Slider(
                value: Binding(
                    get: { player.state.progress },
                    set: { newValue in
                        let duration = player.state.duration
                        guard duration > 0 else { return }
                        Task { await player.seek(to: newValue * duration) }
                    }
                ),
                in: 0...1
            )
            .tint(AURALTheme.accent)
            .disabled(!player.state.canSeek || player.state.duration <= 0)

            HStack {
                Text(formatTime(player.state.position))
                Spacer()
                Text(formatTime(player.state.duration))
            }
            .font(.system(size: 12, weight: .medium, design: .monospaced))
            .foregroundStyle(AURALTheme.textTertiary)
        }
    }

    private var controls: some View {
        VStack(spacing: 20) {
            HStack(spacing: 28) {
                controlButton(
                    systemName: "shuffle",
                    active: player.state.isShuffleEnabled,
                    enabled: player.state.canToggleShuffle,
                    accessibility: "Shuffle"
                ) {
                    player.toggleShuffle()
                }

                controlButton(systemName: "backward.fill", active: false, enabled: player.state.canSkipPrevious, accessibility: "Previous") {
                    Task { await player.skipPrevious() }
                }

                Button {
                    Task { await player.togglePlayPause() }
                } label: {
                    Image(systemName: player.state.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 72))
                        .foregroundStyle(AURALTheme.textPrimary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(player.state.isPlaying ? "Pause" : "Play")

                controlButton(systemName: "forward.fill", active: false, enabled: player.state.canSkipNext, accessibility: "Next") {
                    Task { await player.skipNext() }
                }

                controlButton(
                    systemName: player.state.repeatMode.symbolName,
                    active: player.state.repeatMode != .off,
                    enabled: player.state.canToggleRepeat,
                    accessibility: "Repeat"
                ) {
                    player.cycleRepeatMode()
                }
            }

            if !player.state.canSeek {
                Text("Playback controls are limited for this source in the current build.")
                    .font(.system(size: 12))
                    .foregroundStyle(AURALTheme.textTertiary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private func controlButton(systemName: String, active: Bool, enabled: Bool, accessibility: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(active ? AURALTheme.accent : (enabled ? AURALTheme.textPrimary : AURALTheme.textTertiary))
                .frame(width: 44, height: 44)
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .accessibilityLabel(accessibility)
    }

    private func formatTime(_ time: TimeInterval) -> String {
        guard time.isFinite && time > 0 else { return "0:00" }
        let total = Int(time.rounded())
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
