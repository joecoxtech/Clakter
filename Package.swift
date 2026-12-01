// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Clakter",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "Clakter", path: "Sources/Clakter")
    ]
)
