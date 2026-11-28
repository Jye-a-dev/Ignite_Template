import Foundation
import Ignite

/// Root Ignite site configuration.
public struct IgniteTemplateSite: Site {
    public var name = "Ignite Template"
    public var titleSuffix = " — Ignite"
    public var author = "Ignite Team"
    public var description: String? = "Production-ready Ignite & Tailwind CSS v4 starter template."
    public var url: URL { AppEnv.current.siteUrl }

    public var homePage: HomePage
    public var errorPage = NotFoundPage()
    public var layout = MainLayout()
    public var lightTheme: (any Theme)? = AppLightTheme()
    public var darkTheme: (any Theme)? = AppDarkTheme()
    public var staticPages: [any StaticPage] = []

    public init() {
        let initialOverview = ExampleOverview(
            eyebrow: "Swift 6 + Ignite + Tailwind CSS v4",
            headline: "Production-Ready Static Architecture",
            subheadline: "Thin pages, feature-based modules, and Zod-validated environment configuration.",
            items: []
        )
        self.homePage = HomePage(overview: initialOverview)
    }

    public mutating func prepare() async throws {
        let overview = await ExampleService().loadOverview()
        homePage = HomePage(overview: overview)
    }
}
