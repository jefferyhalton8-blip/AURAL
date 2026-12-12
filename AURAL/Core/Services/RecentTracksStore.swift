import Foundation

/// Persists recently played tracks locally. This is UI state/history, not provider
/// listening history, and is kept separate per app launch context.
actor RecentTracksStore {
    private let fileURL: URL
    private let maxItems: Int

    init(filename: String = "recent-tracks.json", maxItems: Int = 20) {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        self.fileURL = directory.appendingPathComponent("AURAL", isDirectory: true).appendingPathComponent(filename)
        self.maxItems = maxItems
    }

    func load() -> [Track] {
        guard let data = try? Data(contentsOf: fileURL) else { return [] }
        return (try? JSONDecoder().decode([Track].self, from: data)) ?? []
    }

    func record(_ track: Track) {
        var items = load().filter { $0.id != track.id || $0.source != track.source }
        items.insert(track, at: 0)
        if items.count > maxItems { items = Array(items.prefix(maxItems)) }
        save(items)
    }

    func clear() {
        try? FileManager.default.removeItem(at: fileURL)
    }

    private func save(_ tracks: [Track]) {
        let directory = fileURL.deletingLastPathComponent()
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        guard let data = try? JSONEncoder().encode(tracks) else { return }
        try? data.write(to: fileURL, options: [.atomic])
    }
}
