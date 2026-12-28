// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ManderleyKit",
    defaultLocalization: "en",
    platforms: [.iOS(.v18)],
    products: [
        .library(
            name: "ManderleyKit",
            targets: ["ManderleyDomain", "ManderleyData", "ManderleyPresentation"]
        )
    ],
    dependencies: [
        // Pinned: 0.1.x may change its API. Repeat the login and encryption checks before upgrading.
        .package(url: "https://github.com/kitknox/rootshell-vnc.git", exact: "0.1.62")
    ],
    targets: [
        .target(name: "ManderleyDomain"),
        .target(
            name: "ManderleyData",
            dependencies: [
                "ManderleyDomain",
                .product(name: "RFBProtocol", package: "rootshell-vnc"),
                .product(name: "RFBTransport", package: "rootshell-vnc"),
                .product(name: "rootshellVNC", package: "rootshell-vnc"),
            ]
        ),
        .target(
            name: "ManderleyPresentation",
            dependencies: [
                "ManderleyDomain",
                .product(name: "rootshellVNC", package: "rootshell-vnc"),
            ],
            resources: [.process("Resources")]
        ),
        .testTarget(name: "ManderleyDomainTests", dependencies: ["ManderleyDomain"]),
        .testTarget(
            name: "ManderleyDataTests",
            dependencies: [
                "ManderleyData",
                .product(name: "RFBProtocol", package: "rootshell-vnc"),
                .product(name: "RFBTransport", package: "rootshell-vnc"),
                .product(name: "rootshellVNC", package: "rootshell-vnc"),
            ]
        ),
        .testTarget(name: "ManderleyPresentationTests", dependencies: ["ManderleyPresentation"]),
    ]
)
