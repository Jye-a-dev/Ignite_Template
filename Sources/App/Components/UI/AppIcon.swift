import Ignite

/// Supported Lucide SVG icon names available across the project.
public enum AppIconName: String, CaseIterable, Sendable {
    case sparkles
    case arrowRight
    case checkCircle
    case terminal

    fileprivate var paths: [String] {
        switch self {
        case .sparkles:
            [
                "M9.937 15.5A2 2 0 0 0 8.5 14.063l-6.135-1.582a.5.5 0 0 1 0-.962"
                    + "L8.5 9.936A2 2 0 0 0 9.937 8.5l1.582-6.135a.5.5 0 0 1 .963 0"
                    + "L14.063 8.5A2 2 0 0 0 15.5 9.937l6.135 1.581a.5.5 0 0 1 0 .964"
                    + "L15.5 14.063a2 2 0 0 0-1.437 1.437l-1.582 6.135a.5.5 0 0 1-.963 0z",
                "M20 3v4",
                "M22 5h-4",
                "M4 17v2",
                "M5 18H3"
            ]
        case .arrowRight:
            [
                "M5 12h14",
                "m12 5 7 7-7 7"
            ]
        case .checkCircle:
            [
                "M21.801 10A10 10 0 1 1 17 3.335",
                "m9 11 3 3L22 4"
            ]
        case .terminal:
            [
                "m4 17 6-6-6-6",
                "M12 19h8"
            ]
        }
    }

    /// Resolves an arbitrary string into an `AppIconName`, defaulting to `.sparkles`.
    public static func from(_ rawValue: String) -> AppIconName {
        AppIconName(rawValue: rawValue) ?? .sparkles
    }
}

/// Declarative Lucide inline SVG icon component rendered via Ignite's `Tag` DSL.
public struct AppIcon: HTML {
    private let name: AppIconName
    private let className: String?
    private let accessibilityLabel: String?

    public init(
        _ name: AppIconName,
        className: String? = "h-5 w-5",
        accessibilityLabel: String? = nil
    ) {
        self.name = name
        self.className = className
        self.accessibilityLabel = accessibilityLabel
    }

    public var body: some HTML {
        let svg = Tag("svg") {
            ForEach(name.paths) { pathData in
                Tag("path")
                    .attribute("d", pathData)
            }
        }
        .attribute("xmlns", "http://www.w3.org/2000/svg")
        .attribute("viewBox", "0 0 24 24")
        .attribute("fill", "none")
        .attribute("stroke", "currentColor")
        .attribute("stroke-width", "2")
        .attribute("stroke-linecap", "round")
        .attribute("stroke-linejoin", "round")
        .class(cn("inline-block shrink-0", className))

        if let accessibilityLabel, !accessibilityLabel.isEmpty {
            svg
                .attribute("role", "img")
                .aria(.label, accessibilityLabel)
        } else {
            svg.aria(.hidden, "true")
        }
    }
}
