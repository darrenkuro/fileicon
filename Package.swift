// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "fileicon",
    platforms: [.macOS(.v13)],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser", "1.5.0"..<"1.7.0"),
    ],
    targets: [
        .executableTarget(
            name: "fileicon",
            dependencies: [
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
            ],
            path: "Sources"
        ),
    ]
)
