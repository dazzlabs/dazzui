// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "DazzUIMobile",
  platforms: [.iOS(.v16), .macOS(.v13)],
  products: [.library(name: "DazzUIMobile", targets: ["DazzUIMobile"])],
  targets: [
    .target(name: "DazzUIMobile"),
    .testTarget(name: "DazzUIMobileTests", dependencies: ["DazzUIMobile"]),
  ]
)
