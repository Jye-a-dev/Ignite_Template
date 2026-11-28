import Ignite

/// Default light theme configuration for Ignite.
public struct AppLightTheme: Theme {
    public var colorScheme: ColorScheme = .light
    public var accent: Color = Color(hex: "#10b981")
    public var secondaryAccent: Color = Color(hex: "#0ea5e9")
    public var background: Color = Color(hex: "#ffffff")
    public var primary: Color = Color(hex: "#09090b")

    public init() {}
}

/// Default dark theme configuration for Ignite.
public struct AppDarkTheme: Theme {
    public var colorScheme: ColorScheme = .dark
    public var accent: Color = Color(hex: "#34d399")
    public var secondaryAccent: Color = Color(hex: "#38bdf8")
    public var background: Color = Color(hex: "#09090b")
    public var primary: Color = Color(hex: "#f4f4f5")

    public init() {}
}
