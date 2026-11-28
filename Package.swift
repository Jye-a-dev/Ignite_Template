// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import Foundation
import PackageDescription

let packageDir = Context.packageDirectory
let generatedEnvPath = URL(fileURLWithPath: packageDir)
    .appendingPathComponent("Sources/App/Config/GeneratedEnv.swift")
    .path
let hasGeneratedEnv = FileManager.default.fileExists(atPath: generatedEnvPath)

var appSwiftSettings: [SwiftSetting] = []
if hasGeneratedEnv {
    appSwiftSettings.append(.define("HAS_GENERATED_ENV"))
}

let package = Package(
    name: "App",
    platforms: [
        .macOS(.v14)
    ],
    dependencies: [
        .package(url: "https://github.com/twostraws/Ignite.git", branch: "main")
    ],
    targets: [
        .executableTarget(
            name: "App",
            dependencies: [
                .product(name: "Ignite", package: "Ignite")
            ],
            swiftSettings: appSwiftSettings
        ),
        .testTarget(
            name: "AppTests",
            dependencies: ["App"],
            swiftSettings: appSwiftSettings
        )
    ]
)
