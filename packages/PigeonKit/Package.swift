// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PigeonKit",
    defaultLocalization: "en",
    platforms: [.macOS("14.0"), .iOS(.v17)],
    products: [
        .library(name: "PigeonKit", targets: ["PigeonKit"]),
    ],
    dependencies: [
        .package(path: "../MailKit"),
        .package(url: "https://github.com/lumi-softworks/LumiUI.git", from: "1.18.1"),
        .package(url: "https://github.com/lumi-softworks/LumiKitKeychain.git", from: "1.0.1"),
    ],
    targets: [
        .target(
            name: "PigeonKit",
            dependencies: [
                .product(name: "MailKit", package: "MailKit"),
                .product(name: "LumiUI", package: "LumiUI"),
                .product(name: "KitKeychain", package: "LumiKitKeychain"),
            ]
        ),
        .testTarget(
            name: "PigeonKitTests",
            dependencies: [
                "PigeonKit",
                .product(name: "MailKit", package: "MailKit"),
                .product(name: "KitKeychain", package: "LumiKitKeychain"),
            ]
        ),
    ]
)
