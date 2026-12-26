// swift-tools-version: 5.9
//
// The repository's Swift packages, for a host that depends on DazzUI by its
// GitHub URL: SwiftPM reads a manifest only at a repository's root, so the
// packages under `packages/swift/` are re-exported here with their own
// sources. Each package's own manifest is still the one to work in — its
// playground, its tests and its README — and this file follows it: a target,
// a platform or a dependency changed there is changed here too.
//
//     .package(url: "https://github.com/dazzlabs/dazzui.git", revision: "<commit>")
//
// Pin a revision rather than a version: the repository's tags belong to the
// npm packages.

import Foundation

import PackageDescription

let nativeAPIPath = ProcessInfo.processInfo.environment["NATIVEAPI_SWIFT_PATH"]
  ?? "../../libnativeapi/nativeapi/bindings/swift"

let package = Package(
  name: "DazzUI",
  platforms: [.macOS(.v13), .iOS(.v16)],
  products: [
    .library(name: "DazzUI", targets: ["DazzUI"]),
    .library(name: "DazzUIExtras", targets: ["DazzUIExtras"]),
    .library(name: "DazzUIMobile", targets: ["DazzUIMobile"]),
  ],
  dependencies: [
    .package(name: "NativeAPI", path: nativeAPIPath),
  ],
  targets: [
    .target(
      name: "DazzUI",
      dependencies: [
        .product(
          name: "NativeAPI",
          package: "NativeAPI",
          condition: .when(platforms: [.macOS, .windows, .linux])
        ),
      ],
      path: "packages/swift/DazzUI/Sources/DazzUI"
    ),
    .target(
      name: "DazzUIExtras",
      dependencies: ["DazzUI"],
      path: "packages/swift/DazzUI/Sources/DazzUIExtras"
    ),
    .target(
      name: "DazzUIMobile",
      path: "packages/swift/DazzUIMobile/Sources/DazzUIMobile"
    ),
  ]
)
