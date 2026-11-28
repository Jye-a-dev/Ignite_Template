import Ignite

/// Custom 404 error page rendered to `Build/404.html`.
public struct NotFoundPage: ErrorPage {
    public var title = "Page Not Found"
    public var description = "The requested page could not be found."

    public init() {}

    public var body: some HTML {
        Section {
            Text("404")
                .class("m-0 text-sm font-semibold uppercase tracking-widest text-emerald-400")

            Text(error.title)
                .font(.title1)
                .class("m-0 text-3xl font-bold tracking-tight text-white sm:text-5xl")

            Text(error.description)
                .class("m-0 max-w-md text-center text-base text-zinc-400")

            AppButton("Back to Home", target: "/", variant: .primary)
        }
        .class("mx-auto flex max-w-3xl flex-col items-center justify-center gap-5 px-6 py-24 text-center")
    }
}
