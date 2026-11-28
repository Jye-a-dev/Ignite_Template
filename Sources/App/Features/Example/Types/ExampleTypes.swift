import Foundation

/// Highlighted capability item rendered in the Example feature showcase.
public struct ExampleFeatureItem: Codable, Sendable, Identifiable {
    public let id: String
    public let title: String
    public let summary: String
    public let badge: String
    public let iconName: String

    public init(id: String, title: String, summary: String, badge: String, iconName: String) {
        self.id = id
        self.title = title
        self.summary = summary
        self.badge = badge
        self.iconName = iconName
    }
}

/// View model representing the showcase section on the home page.
public struct ExampleOverview: Codable, Sendable {
    public let eyebrow: String
    public let headline: String
    public let subheadline: String
    public let items: [ExampleFeatureItem]

    public init(
        eyebrow: String,
        headline: String,
        subheadline: String,
        items: [ExampleFeatureItem]
    ) {
        self.eyebrow = eyebrow
        self.headline = headline
        self.subheadline = subheadline
        self.items = items
    }
}
