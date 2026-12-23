// swift-tools-version:5.9
import PackageDescription

var cibles: [Target] = [
    .target(name: "LunacryptMoteur"),
    .executableTarget(name: "lunacrypt-outil", dependencies: ["LunacryptMoteur"]),
    .testTarget(name: "LunacryptMoteurTests", dependencies: ["LunacryptMoteur"]),
]

#if os(Windows)
// La version PC (Lunacrypt.exe) : fenêtre Win32 en C, hôte en Swift. Voir .github/workflows/windows.yml.
cibles += [
    .target(name: "CFenetre", linkerSettings: ["user32", "gdi32", "winmm", "dwmapi"].map { .linkedLibrary($0) }),
    .executableTarget(name: "lunacrypt-pc", dependencies: ["LunacryptMoteur", "CFenetre"],
                      linkerSettings: [.unsafeFlags(["-Xlinker", "/SUBSYSTEM:WINDOWS", "-Xlinker", "/ENTRY:mainCRTStartup"])]),   // pas de console
]
#endif

// Moteur de Lunacrypt en Swift pur (Foundation seulement) : compile sous Windows, Linux, macOS et iOS.
let package = Package(
    name: "Lunacrypt",
    platforms: [.iOS(.v17), .macOS(.v13)],
    products: [
        .library(name: "LunacryptMoteur", targets: ["LunacryptMoteur"]),
    ],
    targets: cibles,
    swiftLanguageVersions: [.v5]
)
