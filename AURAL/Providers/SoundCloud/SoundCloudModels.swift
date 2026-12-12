import Foundation

struct SoundCloudTrack: Decodable {
    let id: Int
    let title: String?
    let duration: Int?
    let artwork_url: String?
    let permalink_url: String?
    let streamable: Bool?
    let access: String?
    let stream_url: String?
    let user: SoundCloudUser?

    func toTrack() -> Track {
        let resolvedTitle = (title ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let artist = user?.username?.trimmingCharacters(in: .whitespacesAndNewlines)
        let artwork = artwork_url?.replacingOccurrences(of: "-large", with: "-t500x500")

        return Track(
            id: "soundcloud:\(id)",
            source: .soundCloud,
            title: resolvedTitle.isEmpty ? "Untitled track" : resolvedTitle,
            artistName: (artist?.isEmpty == false ? artist : nil) ?? "Unknown artist",
            artworkURL: artwork.flatMap(URL.init(string:)),
            duration: duration.map { TimeInterval($0) / 1000.0 },
            playbackURI: "soundcloud:tracks:\(id)",
            externalURL: permalink_url.flatMap(URL.init(string:)),
            isPlayable: (access == "playable" || access == nil) && (streamable ?? true),
            previewURL: nil
        )
    }
}

struct SoundCloudUser: Decodable {
    let username: String?
}

struct SoundCloudMe: Decodable {
    let username: String?
    let permalink_url: String?
}
