import FluentIcons
import SwiftUI

#if os(Windows) || os(Linux) || CROSS_SWIFTUI_HARMONY
  import class NativeAPI.Clipboard
#elseif os(WASI)
  import JavaScriptKit
#endif

public struct CopyButton: View {
  public var value: String
  public var showLabel: Bool
  public var enabled: Bool
  public var size: ControlSize
  public var copyLabel: String
  public var copiedLabel: String
  /// Called after the platform confirms the clipboard write.
  public var onCopy: (() -> Void)?
  #if os(macOS)
    public var pasteboard: NSPasteboard = .general
  #endif
  @State private var tick: UUID?
  public init(
    value: String, showLabel: Bool = false, enabled: Bool = true, size: ControlSize = .medium,
    copyLabel: String = "Copy", copiedLabel: String = "Copied", onCopy: (() -> Void)? = nil
  ) {
    self.value = value
    self.showLabel = showLabel
    self.enabled = enabled
    self.size = size
    self.copyLabel = copyLabel
    self.copiedLabel = copiedLabel
    self.onCopy = onCopy
  }
  public var body: some View {
    let label = tick == nil ? copyLabel : copiedLabel
    let icon: FluentIcon = tick == nil ? .copy16Regular : .checkmark16Regular
    Group {
      if showLabel {
        Button(size: size, leading: Icon(icon), enabled: enabled, action: copy) { Text(label) }
      } else {
        IconButton(label: label, icon: icon, size: size, enabled: enabled, action: copy)
      }
    }.task(id: tick) {
      guard tick != nil else { return }
      try? await Task.sleep(for: .seconds(1.6))
      if !Task.isCancelled { tick = nil }
    }.onChange(of: value) { _ in tick = nil }
  }
  private func copy() {
    let text = value
    #if os(macOS)
      pasteboard.clearContents()
      guard pasteboard.setString(text, forType: .string) else { return }
    #elseif os(Windows) || os(Linux) || CROSS_SWIFTUI_HARMONY
      guard NativeAPI.Clipboard.shared.writeText(text) else { return }
    #elseif os(WASI)
      guard let clipboard = JSObject.global.navigator.clipboard.object,
        let promise = clipboard.writeText!(text).object
      else { return }
      _ = JSPromise(unsafelyWrapping: promise).then(
        success: { _ in
          tick = UUID()
          onCopy?()
          return .undefined
        }, failure: { _ in .undefined })
      return
    #endif
    #if os(macOS) || os(Windows) || os(Linux) || CROSS_SWIFTUI_HARMONY
      tick = UUID()
      onCopy?()
    #endif
  }

}
