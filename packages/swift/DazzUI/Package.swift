// swift-tools-version: 5.9
//
// The DazzUI design system for SwiftUI — the platform sibling of
// `packages/js/dazzui` and `packages/dart/dazzui`. Same tokens, same four
// themes, same components.
//
// Built-in chrome icons ship as embedded Phosphor Icons regular vector paths
// with zero external icon dependencies; hosts can supply SF Symbols, Lucide,
// Phosphor, Fluent, or custom SwiftUI views through `.icons(...)`.

import Foundation

import PackageDescription

let nativeAPIPath = ProcessInfo.processInfo.environment["NATIVEAPI_SWIFT_PATH"]
  ?? "../../../../../libnativeapi/nativeapi/bindings/swift"

#if os(Windows)
let crossSwiftPath = ProcessInfo.processInfo.environment["CROSS_SWIFTUI_PATH"]
  ?? "../../../../../libnativeapi/crossswift"
let windowsSwiftUIDependency: [Target.Dependency] = [
  .product(name: "SwiftUI", package: "CrossSwift")
]
#else
let windowsSwiftUIDependency: [Target.Dependency] = []
#endif

let package = Package(
  name: "DazzUI",
  platforms: [.macOS(.v14), .iOS(.v17)],
  products: [
    .library(name: "DazzUIDock", targets: ["DazzUIDock"]),
    .library(name: "DazzUI", targets: ["DazzUI"]),
    .library(name: "DazzUIText", targets: ["DazzUIText"]),
  ],
  dependencies: [
    .package(name: "NativeAPI", path: nativeAPIPath),
  ],
  targets: [
    .target(
      name: "DazzUIDock",
      dependencies: [
        "DazzUI",
        .product(name: "NativeAPI", package: "NativeAPI"),
      ] + windowsSwiftUIDependency
    ),
    // The platform-free text module (Markdown, QR, TOML). It has no
    // dependencies so the Rust and Dart packages can compile the same sources.
    .target(name: "DazzUIText", path: "Sources/DazzUIText"),
    .target(
      name: "DazzUI",
      dependencies: [
        "DazzUIText",
        .product(name: "NativeAPI", package: "NativeAPI"),
      ] + windowsSwiftUIDependency
    ),
    .testTarget(name: "DazzUITextTests", dependencies: ["DazzUIText"]),
    .testTarget(name: "DazzUITests", dependencies: ["DazzUI", "DazzUIDock", "DazzUIText"] + windowsSwiftUIDependency)
  ]
)

// Consumers opt into content views separately from the core component library.
package.products.append(.library(name: "DazzUIExtras", targets: ["DazzUIExtras"]))
package.targets.append(.target(name: "DazzUIExtras", dependencies: ["DazzUI"] + windowsSwiftUIDependency))

#if os(Windows)
package.dependencies.append(.package(name: "CrossSwift", path: crossSwiftPath))
package.targets.append(
  .testTarget(
    name: "DazzUIWindowsTests",
    dependencies: [
      "DazzUI",
      .product(name: "SwiftUI", package: "CrossSwift"),
      .product(name: "NativeAPI", package: "NativeAPI"),
    ],
    path: "Tests/Windows",
    // The legacy HWND harness still imports the retired WindowsDrawingBackend.
    // Keep the renderer suite independent of that host until its port lands.
    exclude: ["NativeWindowTests.swift"]
  )
)
#endif
