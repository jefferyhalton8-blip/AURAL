import Foundation

struct HTTPClient: Sendable {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func data(for request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        return (data, http)
    }

    func getJSON<T: Decodable>(_ type: T.Type, request: URLRequest) async throws -> T {
        let (data, response) = try await data(for: request)
        guard (200..<300).contains(response.statusCode) else {
            let body = String(data: data, encoding: .utf8) ?? ""
            throw APIError.httpStatus(response.statusCode, body)
        }
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError.decoding(error)
        }
    }
}

enum APIError: LocalizedError {
    case httpStatus(Int, String)
    case decoding(Error)
    case missingConfiguration
    case unsupported(String)

    var errorDescription: String? {
        switch self {
        case .httpStatus(let status, let body):
            if body.isEmpty { return "Request failed with status \(status)." }
            return "Request failed (\(status)): \(body.prefix(180))"
        case .decoding(let error):
            return "Could not read the server response: \(error.localizedDescription)"
        case .missingConfiguration:
            return "This provider is not configured."
        case .unsupported(let message):
            return message
        }
    }
}
