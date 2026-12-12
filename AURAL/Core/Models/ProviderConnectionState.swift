import Foundation

enum ProviderConnectionState: Equatable, Sendable {
    case disconnected
    case connecting
    case connected(accountName: String?)
    case error(String)

    var isConnected: Bool {
        if case .connected = self { return true }
        return false
    }

    var statusLabel: String {
        switch self {
        case .disconnected:
            "Not connected"
        case .connecting:
            "Connecting…"
        case .connected(let accountName):
            accountName.map { "Connected as \($0)" } ?? "Connected"
        case .error(let message):
            message
        }
    }
}
