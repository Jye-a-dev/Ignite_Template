import Foundation

/// Data source for the Example feature using `HttpClient` with safe local fallback for static builds.
public struct ExampleApi: Sendable {
    private let client: HttpClient

    public init(client: HttpClient = .shared) {
        self.client = client
    }

    /// Attempts to fetch feature overview data from `API_BASE_URL/example/overview`.
    public func fetchRemoteOverview() async throws -> ExampleOverview {
        let response: ApiResponse<ExampleOverview> = try await client.get("example/overview")
        return response.data
    }
}
