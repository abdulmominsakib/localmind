// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "apple_mlx",
    platforms: [
        .iOS("17.0")
    ],
    products: [
        .library(name: "apple-mlx", targets: ["apple_mlx"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework"),
        // The FoundationModels adapter needs iOS 27 SDK types; we do not use it.
        .package(
            url: "https://github.com/ml-explore/mlx-swift-lm",
            .upToNextMinor(from: "3.33.0"),
            traits: []
        ),
        .package(url: "https://github.com/huggingface/swift-transformers", from: "1.3.0"),
    ],
    targets: [
        .target(
            name: "apple_mlx",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework"),
                .product(name: "MLXLLM", package: "mlx-swift-lm"),
                .product(name: "MLXLMCommon", package: "mlx-swift-lm"),
                .product(name: "Tokenizers", package: "swift-transformers"),
            ],
            swiftSettings: [.swiftLanguageMode(.v5)]
        )
    ]
)
