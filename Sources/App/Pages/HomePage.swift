import Ignite

/// Thin root page (`/`) delegating UI rendering to `ExampleShowcase`.
public struct HomePage: StaticPage {
    public var title = "Home"
    public var description = "Production-ready Ignite & Tailwind CSS v4 starter template."

    private let overview: ExampleOverview

    public init(overview: ExampleOverview) {
        self.overview = overview
    }

    public var body: some HTML {
        ExampleShowcase(overview: overview)
    }
}
