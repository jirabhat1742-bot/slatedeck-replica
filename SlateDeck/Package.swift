// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SlateDeck",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(name: "SlateDeck", targets: ["SlateDeck"])
    ],
    targets: [
        .target(
            name: "SlateDeck",
            path: "Sources"
        )
    ]
)
