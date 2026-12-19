# DazzUI for SwiftUI

These rules apply to the SwiftUI implementation in `packages/swift/DazzUI`,
including DazzUI, DazzUIDock and DazzUIExtras. Follow them when writing
generators that emit Swift code for those libraries.

1. **SwiftUI is the only Apple framework the library may use.** Do not import
   or call AppKit, UIKit, Foundation, CoreFoundation, CoreGraphics, Combine
   or other Apple frameworks directly. This includes APIs exposed through
   another module's imports and types in public signatures.
2. **Use only SwiftUI and NativeAPI.** Build controls and interactions with
   SwiftUI. Use NativeAPI's Swift binding for platform services such as
   clipboard access, file dialogs, windows, displays and native menus.
   Keep platform implementations in NativeAPI. Avoid repeating platform
   checks in individual controls.
3. **Defer unsupported features.** If NativeAPI lacks a capability, you can
   [open an upstream issue](https://github.com/libnativeapi/nativeapi/issues)
   describing the use case, expected behaviour and affected platforms.
   Do not add a local platform bridge or a temporary framework dependency.
4. **Write the same SwiftUI code for every SwiftUI implementation.** Do not
   import CrossSwift modules, test for `canImport(CrossSwiftUIRuntime)`, use
   `CROSS_SWIFTUI_*` flags or infer CrossSwift from the target OS, WASI or
   the presence of another module. Do not add CrossSwift-specific adapters
   or workarounds. Use the capabilities reported by NativeAPI when a
   service is optional.
5. **Treat NativeAPI as a required dependency.** Import NativeAPI directly.
   Do not use `#if canImport(NativeAPI)`, equivalent import probes or
   platform checks to decide whether the module is available.

Existing platform-specific code is migration work. It does not establish
an exception to these rules.
