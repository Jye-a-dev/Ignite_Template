import Foundation

/// Standard API envelope for single-resource JSON responses.
public struct ApiResponse<T: Codable & Sendable>: Codable, Sendable {
    public let data: T
    public let message: String?

    public init(data: T, message: String? = nil) {
        self.data = data
        self.message = message
    }
}

/// Pagination metadata returned alongside list endpoints.
public struct PaginationMeta: Codable, Sendable {
    public let page: Int
    public let perPage: Int
    public let totalItems: Int
    public let totalPages: Int

    public init(page: Int, perPage: Int, totalItems: Int, totalPages: Int) {
        self.page = page
        self.perPage = perPage
        self.totalItems = totalItems
        self.totalPages = totalPages
    }
}

/// Standard API envelope for paginated collection responses.
public struct PaginatedResponse<T: Codable & Sendable>: Codable, Sendable {
    public let items: [T]
    public let meta: PaginationMeta

    public init(items: [T], meta: PaginationMeta) {
        self.items = items
        self.meta = meta
    }
}
