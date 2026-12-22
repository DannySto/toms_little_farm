// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FarmLogic",
    platforms: [.macOS(.v14), .iOS(.v17)],
    products: [
        .library(name: "FarmLogic", targets: ["FarmLogic"])
    ],
    targets: [
        .target(
            name: "FarmLogic",
            path: "Core",
            exclude: ["AudioManager.swift"]
        ),
        .testTarget(
            name: "FarmLogicTests",
            dependencies: ["FarmLogic"],
            path: "Tests",
            resources: ["Garden", "FarmMap", "Field", "Orchard"].map { name in
                .copy("../Assets.xcassets/\(name)Background.imageset/\(name)Background.png")
            }
        )
    ]
)
