// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PizzaCore",
    platforms: [.iOS(.v17), .macOS(.v14), .watchOS(.v10)],
    products: [.library(name: "PizzaCore", targets: ["PizzaCore"])],
    targets: [
        .target(name: "PizzaCore"),
        .testTarget(name: "PizzaCoreTests", dependencies: ["PizzaCore"])
    ]
)
