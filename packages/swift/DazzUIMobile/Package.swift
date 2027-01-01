// swift-tools-version: 5.9
import Foundation
import PackageDescription

let nativeAPIPath = ProcessInfo.processInfo.environment["NATIVEAPI_SWIFT_PATH"]
  ?? "../../../../../libnativeapi/nativeapi/bindings/swift"

let package = Package(
  name: "DazzUIMobile",
  platforms: [.iOS(.v16), .macOS(.v13)],
  products: [.library(name: "DazzUIMobile", targets: ["DazzUIMobile"])],
  dependencies: [.package(name: "NativeAPI", path: nativeAPIPath)],
  targets: [
    .target(
      name: "DazzUIMobile",
      dependencies: [.product(name: "NativeAPI", package: "NativeAPI")]
    ),
    .testTarget(name: "DazzUIMobileTests", dependencies: ["DazzUIMobile"]),
  ]
)
