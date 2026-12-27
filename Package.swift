// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "DayFlow",
    platforms: [.macOS(.v13)],
    products: [.executable(name: "DayFlow", targets: ["DayFlow"])],
    targets: [.executableTarget(name: "DayFlow")]
)
