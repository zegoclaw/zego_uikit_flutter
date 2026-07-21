// swift-tools-version: 5.9
//
// Package.swift for zego_uikit
// Enables Swift Package Manager integration on iOS as required by Flutter 3.44+.
// CocoaPods path is preserved via zego_uikit.podspec for backward compatibility.
//
// Reference: https://docs.flutter.dev/packages-and-plugins/swift-package-manager
//
// ⚠️ Stage 1 status (2026-07-22):
//   The ZEGO native SDK packages (`zego_express_engine`, `ZegoUIKitReport`) are not yet
//   published as SPM packages. The targets below are placeholders and will be replaced
//   with real `.binaryTarget(...)` entries once Stage 2 lands (Q4 2026,
//   owned by ZEGO platform team, coordinated by Ray Zhang).
//   See ../SPM_MIGRATION.md for the full roadmap.
//
import PackageDescription

let package = Package(
    name: "zego_uikit",
    platforms: [
        .iOS("13.0")
    ],
    products: [
        .library(name: "zego-uikit", targets: ["zego_uikit"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
        // TODO (Stage 2): replace with real binary targets once native SDK ships
        //   .binaryTarget(
        //     name: "ZegoExpressEngine",
        //     url: "https://github.com/zegocloud/zego_express_engine_ios_swiftpm/releases/download/<ver>/ZegoExpressEngine.xcframework.zip",
        //     checksum: "<sha256>"
        //   ),
        //   .binaryTarget(
        //     name: "ZegoUIKitReport",
        //     url: "https://github.com/zegocloud/ZegoUIKitReport/releases/download/0.3.0/ZegoUIKitReport.xcframework.zip",
        //     checksum: "<sha256>"
        //   ),
        //   .package(url: "https://github.com/kean/Get.git", from: "2.1.0"),  // Masonry SPM shim
    ],
    targets: [
        .target(
            name: "zego_uikit",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
                // TODO (Stage 2): uncomment once the binary targets above are real
                //   "ZegoExpressEngine",
                //   "ZegoUIKitReport",
            ],
            resources: [
                .process("Assets")
            ],
            cSettings: [
                .headerSearchPath("include/zego_uikit")
            ]
        )
    ]
)
