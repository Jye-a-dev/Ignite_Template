func runSite() async throws {
    var site = IgniteTemplateSite()
    try await site.publish()
}

try await runSite()
