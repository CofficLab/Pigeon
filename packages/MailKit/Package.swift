// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MailKit",
    defaultLocalization: "en",
    platforms: [
        .macOS("13.1"),
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "MailKit",
            targets: ["MailKit"]
        )
    ],
    dependencies: [
        // MailCore2 以 vendored xcframework 引入（本地 binary target），
        // 见 Mail 客户端方案的 Spike 结论（docs/plans/2026-10-01-mail-client-plugin.md，已完成归档）。
        // 官方 SPM binary 仅含 macos-x86_64，不适用于 Apple Silicon，
        // 因此由本地构建产物提供 macos-arm64 slice。
    ],
    targets: [
        .target(
            name: "MailKit",
            dependencies: [
                .target(name: "MailCore2"),
            ],
            path: ".",
            exclude: ["Tests", "Vendor", "README.md"],
            sources: ["Sources"]
        ),
        .binaryTarget(
            name: "MailCore2",
            path: "Vendor/MailCore2.xcframework"
        ),
        .testTarget(
            name: "MailKitTests",
            dependencies: ["MailKit", "MailCore2"],
            path: "Tests"
        )
    ],
    // 与 PigeonKit / Lumi 依赖图保持一致：根包 tools-version ≥ 6.0 时才允许
    // LumiProviders ↔ LumiKitTestSupport 的循环依赖统一解析。语言模式保持 v5 以免引入并发检查。
    swiftLanguageModes: [.v5]
)
