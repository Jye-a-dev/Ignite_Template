import Foundation

#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif

/// Errors produced by `HttpClient` during network requests or JSON decoding.
public enum HttpClientError: Error, LocalizedError, Sendable {
    case invalidEndpoint(String)
    case invalidResponse
    case httpStatus(Int, String)
    case decodingFailed(String)

    public var errorDescription: String? {
        switch self {
        case .invalidEndpoint(let path):
            "Invalid endpoint path: \(path)"
        case .invalidResponse:
            "Received a non-HTTP response from server."
        case .httpStatus(let code, let body):
            "HTTP request failed with status \(code): \(body)"
        case .decodingFailed(let detail):
            "Failed to decode JSON response: \(detail)"
        }
    }
}

/// Async/await `URLSession` client anchored to `AppEnv.current.apiBaseUrl`.
public struct HttpClient: Sendable {
    public static let shared = HttpClient(baseUrl: AppEnv.current.apiBaseUrl)

    private let baseUrl: URL
    private let session: URLSession

    public init(baseUrl: URL, session: URLSession = .shared) {
        self.baseUrl = baseUrl
        self.session = session
    }

    /// Performs a `GET` request relative to `baseUrl` and decodes a JSON payload.
    public func get<T: Decodable & Sendable>(
        _ endpoint: String,
        headers: [String: String] = [:],
        decoder: JSONDecoder = JSONDecoder()
    ) async throws -> T {
        let url = try resolveUrl(for: endpoint)
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }

        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw HttpClientError.invalidResponse
        }

        guard (200..<300).contains(httpResponse.statusCode) else {
            let bodyText = String(data: data, encoding: .utf8) ?? ""
            throw HttpClientError.httpStatus(httpResponse.statusCode, bodyText)
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw HttpClientError.decodingFailed(error.localizedDescription)
        }
    }

    private func resolveUrl(for endpoint: String) throws -> URL {
        if let absolute = URL(string: endpoint), absolute.scheme != nil {
            return absolute
        }

        let trimmed = endpoint.hasPrefix("/") ? String(endpoint.dropFirst()) : endpoint
        guard let resolved = URL(string: trimmed, relativeTo: normalizedBaseUrl()) else {
            throw HttpClientError.invalidEndpoint(endpoint)
        }

        return resolved
    }

    private func normalizedBaseUrl() -> URL {
        let raw = baseUrl.absoluteString
        if raw.hasSuffix("/") {
            return baseUrl
        }
        return URL(string: "\(raw)/") ?? baseUrl
    }
}
