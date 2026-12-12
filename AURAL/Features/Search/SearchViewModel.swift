import Combine
import Foundation

@MainActor
final class SearchViewModel: ObservableObject {
    @Published var query: String = "" {
        didSet { scheduleSearch() }
    }
    @Published private(set) var results: [Track] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var hasSearched = false

    private let registry: ProviderRegistry
    private var searchTask: Task<Void, Never>?
    private var activeRequestID = UUID()

    init(registry: ProviderRegistry) {
        self.registry = registry
    }

    var selectedSource: MusicSource { registry.activeSource }

    func selectSource(_ source: MusicSource) {
        guard source != registry.activeSource else { return }
        registry.setActiveSource(source)
        // Never show results from a previous provider after switching.
        results = []
        errorMessage = nil
        hasSearched = false
        if !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            performSearch(immediately: true)
        }
    }

    func retry() {
        performSearch(immediately: true)
    }

    private func scheduleSearch() {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            searchTask?.cancel()
            results = []
            errorMessage = nil
            isLoading = false
            hasSearched = false
            return
        }
        performSearch(immediately: false)
    }

    private func performSearch(immediately: Bool) {
        searchTask?.cancel()
        let requestID = UUID()
        activeRequestID = requestID
        let querySnapshot = query
        let sourceSnapshot = registry.activeSource
        let provider = registry.provider(for: sourceSnapshot)

        searchTask = Task {
            if !immediately {
                try? await Task.sleep(for: .milliseconds(350))
            }
            guard !Task.isCancelled else { return }

            let trimmed = querySnapshot.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { return }

            await MainActor.run {
                guard self.activeRequestID == requestID else { return }
                self.isLoading = true
                self.errorMessage = nil
            }

            do {
                let tracks = try await provider.searchTracks(query: trimmed, limit: 25)
                guard !Task.isCancelled else { return }
                await MainActor.run {
                    // Guard against stale responses and provider switches.
                    guard self.activeRequestID == requestID,
                          self.registry.activeSource == sourceSnapshot else { return }
                    self.results = tracks.filter { $0.source == sourceSnapshot }
                    self.hasSearched = true
                    self.isLoading = false
                }
            } catch {
                guard !Task.isCancelled else { return }
                await MainActor.run {
                    guard self.activeRequestID == requestID,
                          self.registry.activeSource == sourceSnapshot else { return }
                    self.results = []
                    self.hasSearched = true
                    self.isLoading = false
                    self.errorMessage = HomeViewModel.userFacingMessage(for: error, source: sourceSnapshot)
                }
            }
        }
    }
}

