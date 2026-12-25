// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "tis-elf",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "TIS ELF", targets: ["TIS ELF"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/tis-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
    ],
    targets: [
        .target(
            name: "TIS ELF",
            dependencies: [
                .product(name: "TIS", package: "tis-publications"),
                .product(name: "Standard Library Extensions", package: "standard-library-extensions"),
                .product(name: "Product Macro", package: "product"),
            ]
        ),
        .testTarget(
            name: "TIS ELF Tests",
            dependencies: [.target(name: "TIS ELF")]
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
