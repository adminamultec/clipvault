// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ClipVault",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "ClipVault", targets: ["ClipVault"])
    ],
    targets: [
        .executableTarget(
            name: "ClipVault",
            path: "Sources/ClipVault",
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("SwiftUI"),
                .linkedFramework("Carbon"),
                .linkedFramework("Security"),
                .linkedFramework("CryptoKit"),
                .linkedFramework("Vision"),
                .linkedFramework("PDFKit"),
                .linkedFramework("ApplicationServices"),
                .linkedFramework("ServiceManagement")
            ]
        ),
        .testTarget(
            name: "ClipVaultTests",
            dependencies: ["ClipVault"],
            path: "Tests/ClipVaultTests"
        )
    ]
)
