import Foundation

/// Validation errors for Example feature input and frontmatter data.
public enum ExampleValidationError: Error, LocalizedError, Sendable {
    case emptyField(String)
    case emptyCollection(String)

    public var errorDescription: String? {
        switch self {
        case .emptyField(let field):
            "Example validation failed: '\(field)' must not be empty."
        case .emptyCollection(let field):
            "Example validation failed: '\(field)' must contain at least one item."
        }
    }
}

/// Validates DTOs and frontmatter inputs for the Example feature.
public enum ExampleSchema {
    public static func validate(_ overview: ExampleOverview) throws -> ExampleOverview {
        let headline = overview.headline.trimmingCharacters(in: .whitespacesAndNewlines)
        let subheadline = overview.subheadline.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !headline.isEmpty else {
            throw ExampleValidationError.emptyField("headline")
        }
        guard !subheadline.isEmpty else {
            throw ExampleValidationError.emptyField("subheadline")
        }
        guard !overview.items.isEmpty else {
            throw ExampleValidationError.emptyCollection("items")
        }

        let sanitizedItems = try overview.items.map { item -> ExampleFeatureItem in
            let title = item.title.trimmingCharacters(in: .whitespacesAndNewlines)
            let summary = item.summary.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !title.isEmpty else {
                throw ExampleValidationError.emptyField("item.title")
            }
            guard !summary.isEmpty else {
                throw ExampleValidationError.emptyField("item.summary")
            }
            return ExampleFeatureItem(
                id: item.id,
                title: title,
                summary: summary,
                badge: item.badge,
                iconName: item.iconName
            )
        }

        return ExampleOverview(
            eyebrow: overview.eyebrow,
            headline: headline,
            subheadline: subheadline,
            items: sanitizedItems
        )
    }
}
