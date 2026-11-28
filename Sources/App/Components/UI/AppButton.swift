import Ignite

/// Visual variants supported by `AppButton`.
public enum AppButtonVariant: Sendable {
    case primary
    case secondary
    case ghost

    fileprivate var classes: String {
        switch self {
        case .primary:
            "bg-emerald-500 text-zinc-950 hover:bg-emerald-400 shadow-sm shadow-emerald-500/20"
        case .secondary:
            "border border-zinc-700 bg-zinc-900 text-zinc-100 hover:border-zinc-500 hover:bg-zinc-800"
        case .ghost:
            "text-zinc-300 hover:bg-zinc-800/70 hover:text-white"
        }
    }
}

/// Reusable navigation button built on Ignite's `Link` and Tailwind CSS v4 utilities.
public struct AppButton: HTML {
    private let title: String
    private let target: String
    private let variant: AppButtonVariant
    private let className: String?

    public init(
        _ title: String,
        target: String,
        variant: AppButtonVariant = .primary,
        className: String? = nil
    ) {
        self.title = title
        self.target = target
        self.variant = variant
        self.className = className
    }

    public var body: some HTML {
        Link(target: target) {
            Span(title)
        }
        .role(.none)
        .class(
            cn(
                "inline-flex items-center justify-center gap-2 rounded-xl",
                "px-4 py-2.5 text-sm font-semibold no-underline transition",
                variant.classes,
                className
            )
        )
    }
}
