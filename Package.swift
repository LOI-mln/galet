// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Galet",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "Galet", path: "Sources/Galet")
    ]
)
