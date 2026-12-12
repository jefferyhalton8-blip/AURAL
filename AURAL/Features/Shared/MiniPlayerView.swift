import SwiftUI

struct MiniPlayerView: View {
    @ObservedObject var player: PlaybackCoordinator
    let onOpenNowPlaying: () -> Void

    var body: some View {
        if let track = player.state.currentTrack {
            VStack(spacing: 0) {
                ProgressView(value: player.state.progress)
                    .progressViewStyle(.linear)
                    .tint(AURALTheme.accent)
                    .scaleEffect(x: 1, y: 0.6, anchor: .center)

                HStack(spacing: 12) {
                    Button(action: onOpenNowPlaying) {
                        HStack(spacing: 12) {
                            ArtworkView(url: track.artworkURL, cornerRadius: 10)
                                .frame(width: 48, height: 48)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(track.title)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(AURALTheme.textPrimary)
                                    .lineLimit(1)
                                Text(track.artistName)
                                    .font(.system(size: 13))
                                    .foregroundStyle(AURALTheme.textSecondary)
                                    .lineLimit(1)
                            }
                        }
                    }
                    .buttonStyle(.plain)

                    Spacer(minLength: 8)

                    Button {
                        Task { await player.togglePlayPause() }
                    } label: {
                        Image(systemName: player.state.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(AURALTheme.textPrimary)
                            .frame(width: 40, height: 40)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(player.state.isPlaying ? "Pause" : "Play")
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
            }
            .background(.ultraThinMaterial)
            .background(AURALTheme.elevated.opacity(0.95))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(AURALTheme.divider, lineWidth: 1)
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 6)
            .accessibilityElement(children: .contain)
        }
    }
}
