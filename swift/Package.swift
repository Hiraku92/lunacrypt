// swift-tools-version:5.9
import PackageDescription

// Moteur de Lunacrypt en Swift pur (Foundation seulement) : compile sous Windows, Linux, macOS et iOS.
let package = Package(
    name: "Lunacrypt",
    platforms: [.iOS(.v17), .macOS(.v13)],
    products: [
        .library(name: "LunacryptMoteur", targets: ["LunacryptMoteur"]),
    ],
    targets: [
        .target(name: "LunacryptMoteur"),
        .executableTarget(name: "lunacrypt-outil", dependencies: ["LunacryptMoteur"]),
        .testTarget(name: "LunacryptMoteurTests", dependencies: ["LunacryptMoteur"]),
    ],
    swiftLanguageVersions: [.v5]
)
