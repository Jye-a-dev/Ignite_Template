import Ignite

/// Declarative showcase section for the Example feature.
public struct ExampleShowcase: HTML {
    private let overview: ExampleOverview

    public init(overview: ExampleOverview) {
        self.overview = overview
    }

    public var body: some HTML {
        Section {
            heroSection
            featureGridSection
        }
        .class("mx-auto flex w-full max-w-6xl flex-col gap-16 px-6 py-16 sm:py-24")
    }

    private var heroSection: some HTML {
        Section {
            Section {
                AppIcon(.sparkles, className: "h-4 w-4 text-emerald-400")
                Text(overview.eyebrow)
                    .class("m-0 text-xs font-semibold uppercase tracking-wider text-emerald-300")
            }
            .class(
                cn(
                    "inline-flex w-fit items-center gap-2 rounded-full border",
                    "border-emerald-500/30 bg-emerald-500/10 px-3.5 py-1.5"
                )
            )

            Text(overview.headline)
                .font(.title1)
                .class("m-0 max-w-3xl text-4xl font-bold tracking-tight text-white sm:text-6xl")

            Text(overview.subheadline)
                .class("m-0 max-w-2xl text-base leading-relaxed text-zinc-400 sm:text-lg")

            Section {
                AppButton("Explore Architecture", target: "#architecture", variant: .primary)
                AppButton("Verify 404 Page", target: "/missing-route", variant: .secondary)
            }
            .class("flex flex-wrap items-center gap-3 pt-2")
        }
        .class("flex flex-col gap-6")
    }

    private var featureGridSection: some HTML {
        Section {
            Text("Included Building Blocks")
                .font(.title2)
                .class("m-0 text-xl font-semibold text-white")

            Section {
                ForEach(overview.items) { item in
                    AppCard {
                        Section {
                            Section {
                                AppIcon(AppIconName.from(item.iconName), className: "h-5 w-5 text-emerald-400")
                            }
                            .class(
                                cn(
                                    "flex h-10 w-10 items-center justify-center rounded-xl",
                                    "border border-emerald-500/20 bg-emerald-500/10"
                                )
                            )

                            Text(item.badge)
                                .class(
                                    cn(
                                        "m-0 rounded-full border border-zinc-700 bg-zinc-800",
                                        "px-2.5 py-0.5 text-xs font-medium text-zinc-300"
                                    )
                                )
                        }
                        .class("mb-5 flex items-center justify-between")

                        Text(item.title)
                            .font(.title3)
                            .class("m-0 mb-2 text-lg font-semibold text-white")

                        Text(item.summary)
                            .class("m-0 text-sm leading-relaxed text-zinc-400")
                    }
                }
            }
            .class("grid grid-cols-1 gap-6 md:grid-cols-3")
        }
        .attribute("id", "architecture")
        .class("flex flex-col gap-6")
    }
}
