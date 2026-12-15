// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-9525",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "IETF RFC 9525", targets: ["IETF RFC 9525"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8824", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5280", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-1123", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-791", branch: "main", traits: ["Coder"]),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4291", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
    ],
    targets: [
        .target(
            name: "IETF RFC 9525",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "ISO 8824", package: "iso-8824"),
                .product(name: "IETF RFC 5280", package: "ietf-rfc-5280"),
                .product(name: "IETF RFC 1123", package: "ietf-rfc-1123"),
                .product(name: "IETF RFC 791", package: "ietf-rfc-791"),
                .product(name: "IETF RFC 4291", package: "ietf-rfc-4291"),
                .product(name: "Byte", package: "byte"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 9525 Tests",
            dependencies: [
                .target(name: "IETF RFC 9525"),
                .product(name: "ISO 8824", package: "iso-8824"),
                .product(name: "IETF RFC 5280", package: "ietf-rfc-5280"),
                .product(name: "IETF RFC 1123", package: "ietf-rfc-1123"),
                .product(name: "IETF RFC 791", package: "ietf-rfc-791"),
                .product(name: "IETF RFC 4291", package: "ietf-rfc-4291"),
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
