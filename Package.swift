// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "CheerRulesKit",
    platforms: [
        .iOS(.v16),
        .macOS(.v13),
    ],
    products: [
        .library(
            name: "CheerRulesKit",
            targets: ["CheerRulesKit"]),
    ],
    targets: [
        .target(
            name: "CheerRulesKit"),
        .testTarget(
            name: "CheerRulesKitTests",
            dependencies: ["CheerRulesKit"]),
    ]
)
