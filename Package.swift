// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "dirtidy",
    platforms: [.macOS(.v12)],
    products: [
        .executable(name: "dirtidy", targets: ["dirtidy"]),
    ],
    targets: [
        // The logic lives in a library so the tests can call it directly
        .target(name: "DirtidyCore"),
        .executableTarget(name: "dirtidy", dependencies: ["DirtidyCore"]),
        .testTarget(name: "DirtidyCoreTests", dependencies: ["DirtidyCore"]),
    ]
)
