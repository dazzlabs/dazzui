#!/usr/bin/env bash
# Compile and test SwiftCompose and SwiftArkUI backends in isolated temporary
# packages against a real CrossSwift checkout (or compatible NativeSupport
# directory) without adding CrossSwift to DazzUIMobile's dependency graph or
# importing both native frameworks into the same module.
set -euo pipefail
cd "$(dirname "$0")/.."

crossswift="${1:?pass the path to the CrossSwift checkout (containing Sources/CrossUICore, CrossUIBridge, SwiftCompose, SwiftArkUI)}"
if [[ ! -d "$crossswift/Sources/CrossUICore" ]]; then
  echo "error: missing $crossswift/Sources/CrossUICore (CrossSwift must provide CrossUICore + View/ViewBuilder/State/Binding)" >&2
  exit 1
fi

nativeapi="${NATIVEAPI_SWIFT_PATH:-../../../../../libnativeapi/nativeapi/bindings/swift}"
nativeapi="$(cd "$nativeapi" && pwd)"
dir="$(mktemp -d)"
trap 'rm -rf "$dir"' EXIT

for platform in Compose ArkUI; do
  work="$dir/$platform"
  flag="DAZZ_PROBE_$(echo "$platform" | tr '[:lower:]' '[:upper:]')"
  mkdir -p "$work/Sources/Swift$platform" "$work/Tests"
  cp -R "$crossswift/Sources/CrossUICore" "$crossswift/Sources/CrossUIBridge" "$work/Sources/"
  cp -R "$crossswift/Sources/Swift$platform/"{Runtime,Generated} "$work/Sources/Swift$platform/"
  cp -R Sources/DazzUIMobile "$work/Sources/"
  cp -R Tests/RendererParity "$work/Tests/"
  cp Example/UnifiedGallery.swift "$work/Tests/RendererParity/"
  if [[ "$platform" == "Compose" ]]; then
    cp Example/Entry.Android.swift "$work/Tests/RendererParity/"
  else
    cp Example/Entry.Harmony.swift "$work/Tests/RendererParity/"
  fi

  cat > "$work/Package.swift" <<SWIFT
// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "RendererParity$platform",
  platforms: [.macOS(.v14)],
  dependencies: [.package(name: "NativeAPI", path: "$nativeapi")],
  targets: [
    .target(name: "CrossUICore"),
    .target(name: "CrossUIBridge", dependencies: ["CrossUICore"]),
    .target(name: "Swift$platform", dependencies: ["CrossUIBridge", "CrossUICore"]),
    .target(
      name: "DazzUIMobile",
      dependencies: ["Swift$platform", .product(name: "NativeAPI", package: "NativeAPI")],
      swiftSettings: [.define("$flag")]
    ),
    .testTarget(
      name: "RendererParity",
      dependencies: ["DazzUIMobile", "CrossUIBridge", "Swift$platform"],
      swiftSettings: [.define("$flag")]
    ),
  ]
)
SWIFT
  echo "==> Testing $platform backend ($flag)"
  swift test --package-path "$work" ${SWIFT_TEST_ARGS:-}
done
