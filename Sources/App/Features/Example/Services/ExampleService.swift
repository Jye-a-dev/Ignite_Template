import Foundation

/// Business logic and data mapping for the Example feature.
public struct ExampleService: Sendable {
    private let api: ExampleApi

    public init(api: ExampleApi = ExampleApi()) {
        self.api = api
    }

    /// Resolves validated overview content, falling back cleanly when no backend API is running.
    public func loadOverview(preferRemote: Bool = false) async -> ExampleOverview {
        if preferRemote, let remote = try? await api.fetchRemoteOverview() {
            if let validated = try? ExampleSchema.validate(remote) {
                return validated
            }
        }

        let fallback = defaultOverview()
        return (try? ExampleSchema.validate(fallback)) ?? fallback
    }

    private func defaultOverview() -> ExampleOverview {
        ExampleOverview(
            eyebrow: "Swift 6 + Ignite + Tailwind CSS v4",
            headline: "Production-Ready Static Architecture",
            subheadline:
                "Thin pages, feature-based modules, strict type safety, and "
                + "Zod-validated environment config ready for solo builders and teams.",
            items: [
                ExampleFeatureItem(
                    id: "ignite-dsl",
                    title: "Declarative Ignite DSL",
                    summary:
                        "Compose Site, Layout, StaticPage, and @HTMLBuilder components "
                        + "with zero raw HTML string concatenation.",
                    badge: "Core",
                    iconName: "sparkles"
                ),
                ExampleFeatureItem(
                    id: "tailwind-v4",
                    title: "Tailwind CSS v4 Pipeline",
                    summary:
                        "Built with @tailwindcss/cli and @import \"tailwindcss\"; "
                        + "compiled directly into Assets/css/tailwind.css.",
                    badge: "Styling",
                    iconName: "checkCircle"
                ),
                ExampleFeatureItem(
                    id: "env-port",
                    title: "Zod-Validated .env Config",
                    summary:
                        "Control PORT, SITE_URL, and API_BASE_URL from .env, "
                        + "validated at build time and synced into Swift.",
                    badge: "DX",
                    iconName: "terminal"
                )
            ]
        )
    }
}
