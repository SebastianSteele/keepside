// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "Keepside",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "Keepside", targets: ["Keepside"])
    ],
    targets: [
        .executableTarget(
            name: "Keepside",
            path: "Sources/Keepside",
            resources: [.process("Resources")],
            swiftSettings: [.unsafeFlags(["-parse-as-library"])]
        ),
        .testTarget(
            name: "KeepsideTests",
            dependencies: ["Keepside"],
            path: "Tests/KeepsideTests"
        )
    ]
)
