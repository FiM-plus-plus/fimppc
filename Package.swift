// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "fimppc",
    platforms: [
        .macOS(.v26),
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser.git", from: "1.6.2"),
        .package(url: "https://github.com/palle-k/Covfefe.git", from: "0.6.1"),
        .package(url: "https://github.com/RougeWare/Swift-Concurrency-Tools", from: "0.1.1"),
        .package(url: "https://github.com/RougeWare/Swift-Introspection.git", from: "2.0.0"),
        .package(url: "https://github.com/RougeWare/Swift-Optional-Tools", from: "1.2.0"),
        .package(url: "https://github.com/RougeWare/Swift-Simple-Logging", from: "0.5.2"),
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .executableTarget(
            name: "fimppc",
            dependencies: [
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
                .product(name: "Covfefe", package: "Covfefe"),
                .product(name: "ConcurrencyTools", package: "Swift-Concurrency-Tools"),
                .product(name: "Introspection", package: "Swift-Introspection"),
                .product(name: "OptionalTools", package: "Swift-Optional-Tools"),
                .product(name: "SimpleLogging", package: "Swift-Simple-Logging"),
            ],
            resources: [
                .embedInCode("../../Grammar/FiM++ 1.1 grammar EBNF.txt")
            ],
        ),
    ]
)
