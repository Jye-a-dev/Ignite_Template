import Foundation

/// Supported deployment environments loaded from `.env`.
public enum EnvironmentKind: String, Sendable {
    case development
    case staging
    case production
}

/// Strongly typed application configuration resolved from `GeneratedEnv` with `.env.example` fallbacks.
public struct AppEnv: Sendable {
    public let port: Int
    public let appEnv: EnvironmentKind
    public let siteUrl: URL
    public let apiBaseUrl: URL

    public static let current: AppEnv = {
        let env = ProcessInfo.processInfo.environment

        #if HAS_GENERATED_ENV
            let defaultPort = GeneratedEnv.port
            let defaultAppEnv = GeneratedEnv.appEnv
            let defaultSiteUrl = GeneratedEnv.siteUrl
            let defaultApiBaseUrl = GeneratedEnv.apiBaseUrl
        #else
            let defaultPort = 5000
            let defaultAppEnv = "development"
            let defaultSiteUrl = "http://localhost:5000"
            let defaultApiBaseUrl = "http://localhost:8000/api"
        #endif

        let resolvedPort = env["PORT"].flatMap(Int.init) ?? defaultPort
        let resolvedAppEnvRaw = env["APP_ENV"] ?? defaultAppEnv
        let resolvedAppEnv = EnvironmentKind(rawValue: resolvedAppEnvRaw) ?? .development
        let resolvedSiteUrlString = env["SITE_URL"] ?? defaultSiteUrl
        let resolvedApiBaseUrlString = env["API_BASE_URL"] ?? defaultApiBaseUrl

        let fallbackSiteUrl = URL(filePath: "/")
        let fallbackApiUrl = URL(filePath: "/api")

        let siteUrl =
            URL(string: resolvedSiteUrlString)
            ?? URL(string: "http://localhost:5000")
            ?? fallbackSiteUrl

        let apiBaseUrl =
            URL(string: resolvedApiBaseUrlString)
            ?? URL(string: "http://localhost:8000/api")
            ?? fallbackApiUrl

        return AppEnv(
            port: resolvedPort,
            appEnv: resolvedAppEnv,
            siteUrl: siteUrl,
            apiBaseUrl: apiBaseUrl
        )
    }()
}
