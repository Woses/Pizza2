// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PizzaCore",
    platforms: [.iOS(.v17), .macOS(.v14), .watchOS(.v10)],
    products: [.library(name: "PizzaCore", targets: ["PizzaCore"]),
               .library(name: "PizzaStorage", targets: ["PizzaStorage"])],
    targets: [
        .target(name: "PizzaCore", resources: [.process("Resources")]),
        .target(name: "PizzaStorage", dependencies: ["PizzaCore"]),
        .executableTarget(name: "PizzaWebExport", dependencies: ["PizzaCore"], path: "tools/WebExport"),
        .testTarget(name: "PizzaCoreTests", dependencies: ["PizzaCore"]),
        .testTarget(name: "PizzaStorageTests", dependencies: ["PizzaStorage", "PizzaCore"])
    ]
)
