import SwiftUI

struct SearchView: View {
    @ObservedObject var registry: ProviderRegistry
    @StateObject private var viewModel: SearchViewModel
    @ObservedObject var player: PlaybackCoordinator

    init(registry: ProviderRegistry, player: PlaybackCoordinator) {
        self.registry = registry
        _viewModel = StateObject(wrappedValue: SearchViewModel(registry: registry))
        self.player = player
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Search")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(AURALTheme.textPrimary)
                .padding(.top, 16)

            SourcePicker(selection: bindingSource)

            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(AURALTheme.textSecondary)
                TextField("Search \(registry.activeSource.displayName)", text: $viewModel.query)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .foregroundStyle(AURALTheme.textPrimary)
                    .tint(AURALTheme.accent)
                if !viewModel.query.isEmpty {
                    Button {
                        viewModel.query = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(AURALTheme.textTertiary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(14)
            .background(AURALTheme.elevated)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            Text("Results from \(registry.activeSource.displayName) only")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(AURALTheme.textTertiary)

            content
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 120)
        .background(AURALTheme.background)
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading {
            Spacer()
            ProgressView("Searching \(registry.activeSource.displayName)...")
                .tint(AURALTheme.accent)
                .foregroundStyle(AURALTheme.textSecondary)
                .frame(maxWidth: .infinity)
            Spacer()
        } else if let error = viewModel.errorMessage {
            Spacer()
            EmptyStateView(
                title: "Search unavailable",
                message: error,
                systemImage: "wifi.exclamationmark",
                actionTitle: "Try again",
                action: { viewModel.retry() }
            )
            Spacer()
        } else if viewModel.query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            Spacer()
            EmptyStateView(
                title: "Find your next track",
                message: "Search by song, artist, or mood. Results stay inside \(registry.activeSource.displayName) until you switch sources.",
                systemImage: "magnifyingglass"
            )
            Spacer()
        } else if viewModel.results.isEmpty && viewModel.hasSearched {
            Spacer()
            EmptyStateView(
                title: "No results",
                message: "We couldn't find \"\(viewModel.query)\" on \(registry.activeSource.displayName).",
                systemImage: "music.note.list"
            )
            Spacer()
        } else {
            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(viewModel.results) { track in
                        TrackRowView(
                            track: track,
                            isActive: player.state.currentTrack?.id == track.id && player.state.currentTrack?.source == track.source
                        ) {
                            Task { await player.play(track, queue: viewModel.results) }
                        }
                    }
                }
                .padding(.vertical, 4)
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
