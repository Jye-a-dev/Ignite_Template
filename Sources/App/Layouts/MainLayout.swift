import Ignite

/// Shared document layout loading Tailwind CSS v4 and wrapping all pages with consistent chrome.
public struct MainLayout: Layout {
    public init() {}

    public var body: some Document {
        Head {
            MetaLink(href: "/css/tailwind.css", rel: .stylesheet)
        }

        Body {
            Section {
                headerSection
                Section {
                    content
                }
                .class("flex-1")
                footerSection
            }
            .class("flex min-h-screen flex-col bg-zinc-950 text-zinc-100 antialiased")
        }
        .ignorePageGutters()
    }

    private var headerSection: some HTML {
        Section {
            Section {
                Link(target: "/") {
                    Span("ignite_template")
                }
                .role(.none)
                .class("text-base font-semibold tracking-tight text-white no-underline hover:text-emerald-400")

                Section {
                    Text(AppEnv.current.appEnv.rawValue.uppercased())
                        .class(
                            cn(
                                "m-0 rounded-md border border-zinc-800 bg-zinc-900",
                                "px-2.5 py-1 text-xs font-medium text-zinc-400"
                            )
                        )
                    Link(target: "https://github.com/twostraws/Ignite") {
                        Span("Ignite Docs")
                    }
                    .role(.none)
                    .class("text-sm text-zinc-400 no-underline transition hover:text-white")
                }
                .class("flex items-center gap-4")
            }
            .class("mx-auto flex w-full max-w-6xl items-center justify-between px-6 py-4")
        }
        .class("border-b border-zinc-800/80 bg-zinc-950/80 backdrop-blur-md")
    }

    private var footerSection: some HTML {
        Section {
            Section {
                Text("Built with Swift 6, Ignite & Tailwind CSS v4.")
                    .class("m-0 text-sm text-zinc-500")
                Text("Serving on port \(AppEnv.current.port)")
                    .class("m-0 text-xs font-mono text-zinc-600")
            }
            .class(
                cn(
                    "mx-auto flex w-full max-w-6xl flex-col items-start justify-between",
                    "gap-2 px-6 py-6 sm:flex-row sm:items-center"
                )
            )
        }
        .class("border-t border-zinc-800/80 bg-zinc-950")
    }
}
