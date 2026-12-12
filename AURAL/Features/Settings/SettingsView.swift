import SwiftUI

struct SettingsView: View {
    @ObservedObject var registry: ProviderRegistry
    @StateObject private var viewModel: SettingsViewModel

    init(registry: ProviderRegistry) {
        self.registry = registry
        _viewModel = StateObject(wrappedValue: SettingsViewModel(registry: registry))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Settings")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(AURALTheme.textPrimary)
                    .padding(.top, 16)

                Text("Connect your music sources. AURAL keeps credentials in Keychain and never hardcodes secrets.")
                    .font(.system(size: 15))
                    .foregroundStyle(AURALTheme.textSecondary)

                if let banner = viewModel.bannerMessage {
                    Text(banner)
                        .font(.system(size: 14))
                        .foregroundStyle(AURALTheme.textPrimary)
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(AURALTheme.elevatedSecondary)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }

                connectionCard(for: .spotify)
                connectionCard(for: .soundCloud)

                aboutCard
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 120)
        }
        .background(AURALTheme.background)
        .task { await viewModel.load() }
    }

    private func connectionCard(for source: MusicSource) -> some View {
        let state = viewModel.state(for: source)
        let isWorking = viewModel.isWorkingSource == source

        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(source.displayName)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(AURALTheme.textPrimary)
                    Text(state.statusLabel)
                        .font(.system(size: 14))
                        .foregroundStyle(statusColor(for: state))
                }
                Spacer()
                SourceBadge(source: source)
            }

            Text(connectionDescription(for: source))
                .font(.system(size: 14))
                .foregroundStyle(AURALTheme.textSecondary)

            HStack(spacing: 12) {
                if state.isConnected {
                    Button {
                        Task { await viewModel.disconnect(source) }
                    } label: {
                        actionLabel(title: "Disconnect", isWorking: isWorking, prominent: false)
                    }
                    .buttonStyle(.plain)
                    .disabled(isWorking)
                } else {
                    Button {
                        Task { await viewModel.connect(source) }
                    } label: {
                        actionLabel(title: "Connect", isWorking: isWorking, prominent: true)
                    }
                    .buttonStyle(.plain)
                    .disabled(isWorking)
                }

                if case .error = state {
                    Button("Refresh") {
                        Task { await viewModel.load() }
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AURALTheme.textPrimary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                }
            }
        }
        .padding(18)
        .auralCardBackground()
    }

    private var aboutCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("About AURAL")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(AURALTheme.textPrimary)
            Text("AURAL is an API-ready foundation. Spotify playback requires the official Spotify iOS SDK, the Spotify app installed, and an authorized account. SoundCloud playback requires registered API credentials and authorized stream resolution. No fake tracks, no fake auth, no fake playback.")
                .font(.system(size: 14))
                .foregroundStyle(AURALTheme.textSecondary)
        }
        .padding(18)
        .auralCardBackground()
    }

    private func actionLabel(title: String, isWorking: Bool, prominent: Bool) -> some View {
        HStack(spacing: 8) {
            if isWorking {
                ProgressView()
                    .tint(.white)
                    .scaleEffect(0.8)
            }
            Text(isWorking ? "Working…" : title)
                .font(.system(size: 15, weight: .semibold))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .background(prominent ? AURALTheme.accent : AURALTheme.elevatedSecondary)
        .clipShape(Capsule())
    }

    private func statusColor(for state: ProviderConnectionState) -> Color {
        switch state {
        case .connected: AURALTheme.accent
        case .connecting: AURALTheme.textSecondary
        case .disconnected: AURALTheme.textSecondary
        case .error: AURALTheme.danger
        }
    }

    private func connectionDescription(for source: MusicSource) -> String {
        switch source {
        case .spotify:
            return "Uses Spotify's official iOS auth/App Remote flow. On-demand playback requires Spotify Premium and the Spotify app installed."
        case .soundCloud:
            return "Uses SoundCloud OAuth and official API endpoints. Only streamable tracks are playable; restricted tracks are surfaced as unavailable."
        }
    }
}
