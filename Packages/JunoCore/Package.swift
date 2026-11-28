// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "JunoCore",
    platforms: [.iOS(.v26), .macOS(.v15)],
    products: [
        .library(name: "JunoCore", targets: ["JunoCore"]),
    ],
    targets: [
        .target(name: "JunoCore"),
        .testTarget(name: "JunoCoreTests", dependencies: ["JunoCore"]),
    ]
)
