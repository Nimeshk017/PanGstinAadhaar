// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "PanGstinAadhaar",
    platforms: [
        .iOS(.v13),
        .macOS(.v10_15),
        .tvOS(.v13),
        .watchOS(.v6),
    ],
    products: [
        .library(name: "PanGstinAadhaar", targets: ["PanGstinAadhaar"]),
    ],
    targets: [
        .target(name: "PanGstinAadhaar"),
        .testTarget(
            name: "PanGstinAadhaarTests",
            dependencies: ["PanGstinAadhaar"]
        ),
    ]
)
