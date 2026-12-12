// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "RoughCut",
    platforms: [.macOS(.v26)],
    targets: [
        // Rules and data logic with no SwiftUI, so tests run without the app.
        .target(name: "RoughCutKit"),
        .executableTarget(
            name: "RoughCut",
            dependencies: ["RoughCutKit"],
            // App code runs on the main thread unless you say otherwise.
            swiftSettings: [.defaultIsolation(MainActor.self)]
        ),
        .testTarget(name: "RoughCutKitTests", dependencies: ["RoughCutKit"]),
    ]
)
