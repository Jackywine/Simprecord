// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "Simprecord",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "Simprecord", targets: ["Simprecord"])
    ],
    targets: [
        .executableTarget(
            name: "Simprecord",
            linkerSettings: [
                .linkedFramework("AVFoundation"),
                .linkedFramework("CoreImage"),
                .linkedFramework("ScreenCaptureKit"),
                .linkedFramework("SwiftUI")
            ]
        )
    ]
)
