// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "array",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [

        .library(name: "Array Primitive", targets: ["Array Primitive"]),

        .library(name: "Array Protocol", targets: ["Array Protocol"]),

        .library(name: "Array Small Primitive", targets: ["Array Small Primitive"]),

        .library(name: "Array", targets: ["Array"]),

        .library(name: "Array Test Support", targets: ["Array Test Support"]),
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/store",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/span",
            branch: "main",
            traits: ["Iterator"]
        ),
        .package(
            url: "https://github.com/rule-codes/standard-library-extensions",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/index",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/collection",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/sequence",
            branch: "main"
        ),

        .package(
            url: "https://github.com/rule-codes/buffer",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/buffer-linear",
            branch: "main"
        ),

        .package(
            url: "https://github.com/rule-codes/storage",
            branch: "main",
            traits: ["Memory"]
        ),
        .package(
            url: "https://github.com/rule-codes/iterator",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/cardinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ordinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/memory",
            branch: "main"
        ),

        .package(
            url: "https://github.com/rule-codes/ownership-shared",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/memory-allocation",
            branch: "main",
            traits: ["MemorySmall", "MemoryAllocatorArena", "MemoryInline"]
        ),
    ],
    targets: [

        .target(
            name: "Array Primitive",
            dependencies: [
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Buffer", package: "buffer"),
                .product(
                    name: "Buffer Linear Primitive",
                    package: "buffer-linear"
                ),
                .product(name: "Store", package: "store"),
                .product(
                    name: "Ownership Shared Primitive",
                    package: "ownership-shared"
                ),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory", package: "memory"),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
                .product(
                    name: "Memory Allocator Protocol",
                    package: "memory-allocation"
                ),
                .product(name: "Index", package: "index"),
            ]
        ),

        .target(
            name: "Array Protocol",
            dependencies: [
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Cardinal", package: "cardinal"),
                .target(name: "Array Primitive"),
                .product(name: "Collection", package: "collection"),
                .product(name: "Index", package: "index"),
            ]
        ),

        .target(
            name: "Array Small Primitive",
            dependencies: [
                .target(name: "Array Primitive"),
                .product(name: "Buffer", package: "buffer"),
                .product(
                    name: "Buffer Linear Primitive",
                    package: "buffer-linear"
                ),
                .product(name: "Store", package: "store"),
                .product(name: "Storage", package: "storage"),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
                .product(name: "Memory Small", package: "memory-allocation"),
            ]
        ),

        .target(
            name: "Array",
            dependencies: [
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions"),
                .product(name: "Tagged", package: "tagged"),
                .target(name: "Array Primitive"),
                .target(name: "Array Protocol"),
                .product(name: "Store", package: "store"),
                .product(
                    name: "Ownership Shared Primitive",
                    package: "ownership-shared"
                ),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
                .product(
                    name: "Memory Allocator Protocol",
                    package: "memory-allocation"
                ),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Span", package: "span"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory", package: "memory"),
                .product(
                    name: "Buffer Linear",
                    package: "buffer-linear"
                ),
                .product(
                    name: "Buffer Linear Primitive",
                    package: "buffer-linear"
                ),
                .product(name: "Collection", package: "collection"),
                .product(name: "Index", package: "index"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(
                    name: "Standard Library Extensions",
                    package: "standard-library-extensions"
                ),
            ]
        ),

        .target(
            name: "Array Test Support",
            dependencies: [
                .target(name: "Array"),
                .product(
                    name: "Buffer Test Support",
                    package: "buffer"
                ),
                .product(name: "Ordinal Test Support", package: "ordinal"),
            ],
            path: "Tests/Support"
        ),

        .testTarget(
            name: "Array Tests",
            dependencies: [
                .target(name: "Array"),
                .target(name: "Array Test Support"),
                .product(
                    name: "Tagged",
                    package: "tagged"
                ),
                .product(
                    name: "Ordinal",
                    package: "ordinal"
                ),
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
