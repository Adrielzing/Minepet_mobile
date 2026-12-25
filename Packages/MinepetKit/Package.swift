// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MinepetKit",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "AppFeature", targets: ["AppFeature"]),
    ],
    targets: [
        .target(name: "Core"),
        .target(name: "DesignSystem"),
        .target(name: "AuthFeature", dependencies: ["Core"]),
        .target(name: "PetsFeature", dependencies: ["Core", "DesignSystem"]),
        .target(name: "AppFeature", dependencies: ["Core", "PetsFeature"]),
        .testTarget(name: "CoreTests", dependencies: ["Core"]),
        .testTarget(name: "AuthFeatureTests", dependencies: ["AuthFeature", "Core"]),
        .testTarget(name: "PetsFeatureTests", dependencies: ["Core", "PetsFeature"]),
    ]
)
