import SwiftUI

struct TrackRowView: View {
    let track: Track
    let isActive: Bool
    let onPlay: () -> Void

    var body: some View {
        Button(action: onPlay) {
            HStack(spacing: 14) {
                ArtworkView(url: track.artworkURL, cornerRadius: 10)
                    .frame(width: 56, height: 56)

                VStack(alignment: .leading, spacing: 4) {
                    Text(track.title)
                        .font(.system(size: 16, weight: .semibold, design: .default))
                        .foregroundStyle(AURALTheme.textPrimary)
                        .lineLimit(1)

                    Text(track.artistName)
                        .font(.system(size: 14, weight: .regular, design: .default))
                        .foregroundStyle(AURALTheme.textSecondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 12)

                VStack(alignment: .trailing, spacing: 6) {
                    Text(track.durationLabel)
                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                        .foregroundStyle(AURALTheme.textTertiary)

                    SourceBadge(source: track.source, compact: true)
                }
            }
            .padding(12)
            .background(isActive ? AURALTheme.accentSoft : AURALTheme.elevated)
            .clipShape(RoundedRectangle(cornerRadius: AURALTheme.smallCornerRadius, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Play \(track.title) by \(track.artistName)")
    }
}

struct ArtworkView: View {
    let url: URL?
    var cornerRadius: CGFloat = AURALTheme.cornerRadius

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [AURALTheme.accent.opacity(0.8), AURALTheme.elevatedSecondary],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            if let url {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .empty:
                        ProgressView()
                            .tint(.white)
                    case .failure:
                        placeholder
                    @unknown default:
                        placeholder
                    }
                }
            } else {
                placeholder
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }

    private var placeholder: some View {
        Image(systemName: "music.note")
            .font(.system(size: 20, weight: .semibold))
            .foregroundStyle(.white.opacity(0.85))
    }
}

struct SourceBadge: View {
    let source: MusicSource
    var compact: Bool = false

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: source.systemImage)
                .font(.system(size: compact ? 9 : 11, weight: .semibold))
            Text(source.displayName)
                .font(.system(size: compact ? 10 : 12, weight: .semibold))
        }
        .foregroundStyle(AURALTheme.textPrimary)
        .padding(.horizontal, compact ? 8 : 10)
        .padding(.vertical, compact ? 4 : 6)
        .background(AURALTheme.elevatedSecondary)
        .clipShape(Capsule())
    }
}
