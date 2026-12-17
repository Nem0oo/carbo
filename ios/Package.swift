// swift-tools-version:5.7
// Tests de la logique sans UIKit (pont JS, messages, stockage). L'app est compilée par Theos
// (Makefile) ; ce paquet ne sert qu'à `swift test` (scripts/test.sh, CI).
import PackageDescription

let package = Package(
    name: "CarboCore",
    targets: [
        .target(name: "CarboCore", path: "Sources/CarboCore"),
        .testTarget(name: "CarboCoreTests", dependencies: ["CarboCore"], path: "Tests/CarboCoreTests"),
    ]
)
