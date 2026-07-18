// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "ClientHQ",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "ClientHQ", targets: ["ClientHQ"])
    ],
    targets: [
        .executableTarget(
            name: "ClientHQ",
            path: "Sources/ClientHQ",
            swiftSettings: [.unsafeFlags(["-parse-as-library"])]
        ),
        .testTarget(
            name: "ClientHQTests",
            dependencies: ["ClientHQ"],
            path: "Tests/ClientHQTests"
        )
    ]
)
