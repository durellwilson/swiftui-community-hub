// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SwiftUICommunityHub",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [
        .library(name: "SwiftUICommunityHub", targets: ["SwiftUICommunityHub"]),
    ],
    targets: [
        .target(name: "SwiftUICommunityHub"),
        .testTarget(name: "SwiftUICommunityHubTests", dependencies: ["SwiftUICommunityHub"]),
    ]
)
