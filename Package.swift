// swift-tools-version: 5.6
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "ZenID",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        // ZenID Lite - Core SDK without MS Liveness support
        // Recommended for most apps. Saves ~140MB in app size.
        .library(
            name: "ZenID",
            targets: ["ZenIDDeps"]),

        // ZenID Full - Includes MS Liveness with AzureAIVisionFaceUI.xcframework (~140MB additional)
        // Choose this if you need Microsoft Azure Face Liveness verification.
        .library(
            name: "ZenIDFull",
            targets: ["ZenIDDeps", "AzureAIVisionFaceUI", "ZenIDMSLiveness"]),
    ],
    dependencies: [
        // Floor is deliberately above NFCPassportReader's own >= 3.6.0001: that tag is OpenSSL 3.6.0,
        // still affected by the 2026 CVEs. 3.6.5000 is OpenSSL 3.6.5.
        .package(
            url: "https://github.com/krzyzanowskim/OpenSSL-Package.git",
            .upToNextMinor(from: "3.6.5000")),

        // NFCPassportReader is exposed in ZenID.framework's public API (NFCDocumentModelType uses DGName).
        // Version must match sdk/iOS/ZenID.xcodeproj to ensure ABI compatibility.
        // 2.3.2+ is required - older versions cap OpenSSL at < 3.4.0.
        .package(
            url: "https://github.com/AndyQ/NFCPassportReader.git",
            .upToNextMajor(from: "2.3.3")),
    ],
    targets: [
        // Wrapper target so the ZenID library product transitively links OpenSSL.framework,
        // which the binary ZenID.xcframework references at runtime via NFCPassportReader.
        .target(
            name: "ZenIDDeps",
            dependencies: [
                "ZenID",
                .product(name: "OpenSSL", package: "OpenSSL-Package"),
                .product(name: "NFCPassportReader", package: "NFCPassportReader"),
            ],
            path: "Sources/ZenIDDeps"),

        // Core ZenID framework (required for all versions)
        // All required models are bundled inside this framework
        .binaryTarget(
            name: "ZenID",
            url: "https://github.com/ZenIDTeam/ZenID-ios/releases/download/5.5.19/ZenID.xcframework.zip", checksum: "ddc130b723277a716da81a1fa5e4101576f90988c16d1f30f5f07aa2d4f7e7f8"),

        // Azure AI Vision Face UI framework (optional, only needed for MS Liveness)
        // Adds ~140MB to app size
        .binaryTarget(
            name: "AzureAIVisionFaceUI",
            url: "https://github.com/ZenIDTeam/ZenID-ios/releases/download/5.5.19/AzureAIVisionFaceUI.xcframework.zip", checksum: "c322c4b3946b3989dbe2fc575275e2081ba4d1c01c7ceb52fe11691298950c6a"),

        // MS Liveness integration helpers (SwiftUI + UIKit). Source target — it depends on
        // AzureAIVisionFaceUI, so it ships only in the ZenIDFull product; the Lite ZenID
        // product stays free of the optional Azure dependency.
        .target(
            name: "ZenIDMSLiveness",
            dependencies: ["ZenID", "AzureAIVisionFaceUI"],
            path: "MSLivenessHelpers",
            exclude: ["MSLivenessViewModel.swift", "README.md"]),
    ]
)

// download_frameworks.sh manual-integration source: OpenSSL.xcframework.zip url: "https://github.com/ZenIDTeam/ZenID-ios/releases/download/5.5.19/OpenSSL.xcframework.zip", checksum: "d65b62e104046bf5e61b6668e20a5e418dbcb5c7702890e0ef95aced98dee929"
