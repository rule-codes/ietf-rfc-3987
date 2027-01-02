// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-3987",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "IETF RFC 3987",
            targets: ["IETF RFC 3987"]
        ),
        .library(
            name: "IETF RFC 3987 Foundation Integration",
            targets: ["IETF RFC 3987 Foundation Integration"]
        ),
        .library(name: "IETF RFC 3987 Test Support", targets: ["IETF RFC 3987 Test Support"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/binary",
            branch: "main",
            traits: ["Serializer"]
        ),
        .package(url: "https://github.com/rule-codes/ascii", branch: "main", traits: ["Parser", "Serializer"]),
    ],
    targets: [
        .target(
            name: "IETF RFC 3987",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "Binary", package: "binary"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "ASCII Grammar", package: "ascii"),
            ]

        ),
        .target(
            name: "IETF RFC 3987 Foundation Integration",
            dependencies: [
                .target(name: "IETF RFC 3987"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
            ]

        ),
        .target(
            name: "IETF RFC 3987 Test Support",
            dependencies: [.target(name: "IETF RFC 3987")],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "IETF RFC 3987 Tests",
            dependencies: [
                .target(name: "IETF RFC 3987 Test Support"),
                .target(name: "IETF RFC 3987"),
                .target(name: "IETF RFC 3987 Foundation Integration"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
