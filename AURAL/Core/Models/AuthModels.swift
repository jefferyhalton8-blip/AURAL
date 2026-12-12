import Foundation

struct OAuthTokens: Codable, Equatable, Sendable {
    let accessToken: String
    let refreshToken: String?
    let expiresAt: Date?
    let tokenType: String?
    let scope: String?

    var isExpired: Bool {
        guard let expiresAt else { return false }
        return expiresAt <= Date().addingTimeInterval(30)
    }
}

struct ProviderAuthConfiguration: Sendable {
    let clientID: String
    let redirectURI: String
    let scopes: [String]

    var isConfigured: Bool {
        !clientID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !redirectURI.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

enum AuthError: LocalizedError {
    case missingConfiguration(provider: MusicSource)
    case notImplemented(String)
    case invalidCallback
    case missingToken
    case cancelled

    var errorDescription: String? {
        switch self {
        case .missingConfiguration(let provider):
            return "\(provider.displayName) is not configured. Add the client ID and redirect URI in build settings / Info.plist before connecting."
        case .notImplemented(let message):
            return message
        case .invalidCallback:
            return "The authentication callback was invalid."
        case .missingToken:
            return "The provider did not return an access token."
        case .cancelled:
            return "Authentication was cancelled."
        }
    }
}
