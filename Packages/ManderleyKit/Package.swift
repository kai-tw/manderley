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
        // This is upstream pull request 38, which adds the SRP login that a Mac accepts.
        // Go back to an exact release once one contains it.
        .package(
            url: "https://github.com/kitknox/rootshell-vnc.git",
            revision: "ee642a7444bc41c564b8ef787264d59290a1cb3c")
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
