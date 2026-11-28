import Ignite

/// Reusable surface card container styled with Tailwind CSS v4.
public struct AppCard: HTML {
    private let className: String?
    private let content: AnyHTML

    public init(
        className: String? = nil,
        @HTMLBuilder content: () -> some BodyElement
    ) {
        self.className = className
        self.content = AnyHTML(content())
    }

    public var body: some HTML {
        Section {
            content
        }
        .class(
            cn(
                "rounded-2xl border border-zinc-800 bg-zinc-900/70 p-6",
                "backdrop-blur-sm transition hover:border-emerald-500/40",
                className
            )
        )
    }
}
