// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "CSVTool",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "CSVTool", targets: ["CSVToolApp"])
    ],
    targets: [
        .executableTarget(
            name: "CSVToolApp",
            path: "Sources/CSVToolApp",
            swiftSettings: [
                .unsafeFlags(["-parse-as-library"], .when(platforms: [.macOS]))
            ]
        )
    ]
)
