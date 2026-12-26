#!/usr/bin/env bash
# Compile the three real renderers together without adding mobile SDKs or
# CrossSwift to the production package's dependency graph.
set -euo pipefail
cd "$(dirname "$0")/.."
crossswift="${1:?pass the path to the CrossSwift checkout}"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/Sources" "$work/Tests"
cp -R Sources/DazzUIMobile "$work/Sources/"
cp -R Tests/RendererParity "$work/Tests/"
cp Example/{Entry.Android,Entry.Harmony,UnifiedGallery}.swift "$work/Tests/RendererParity/"
cp -R "$crossswift/Sources/CrossUIBridge" "$work/Sources/"
for framework in SwiftCompose SwiftArkUI; do
  mkdir "$work/Sources/$framework"
  cp -R "$crossswift/Sources/$framework/"{Runtime,Generated} "$work/Sources/$framework/"
done
cat > "$work/Package.swift" <<'SWIFT'
// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "RendererParity",
  platforms: [.macOS(.v14)],
  targets: [
    .target(name: "CrossUIBridge"),
    .target(name: "SwiftCompose", dependencies: ["CrossUIBridge"]),
    .target(name: "SwiftArkUI", dependencies: ["CrossUIBridge"]),
    .target(name: "DazzUIMobile", dependencies: ["SwiftCompose", "SwiftArkUI"]),
    .testTarget(name: "RendererParity",
                dependencies: ["DazzUIMobile", "CrossUIBridge", "SwiftCompose", "SwiftArkUI"]),
  ]
)
SWIFT
swift test --package-path "$work"
