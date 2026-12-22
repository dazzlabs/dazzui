import FluentIcons
import class NativeAPI.Clipboard
import SwiftUI

public struct CopyButton: View {
  public var value: String
  public var showLabel: Bool
  public var enabled: Bool
  public var size: ControlSize
  public var copyLabel: String
  public var copiedLabel: String
  /// Called after the platform confirms the clipboard write.
  public var onCopy: (() -> Void)?
  @State private var copyCount = 0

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
    let canCopy = enabled && Clipboard.shared.isSupported()
    let label = copyCount == 0 ? copyLabel : copiedLabel
    let icon: FluentIcon = copyCount == 0 ? .copy16Regular : .checkmark16Regular
    Group {
      if showLabel {
        Button(size: size, leading: Icon(icon), enabled: canCopy, action: copy) { Text(label) }
      } else {
        IconButton(label: label, icon: icon, size: size, enabled: canCopy, action: copy)
      }
    }.task(id: copyCount) {
      guard copyCount != 0 else { return }
      try? await Task.sleep(for: .seconds(1.6))
      if !Task.isCancelled { copyCount = 0 }
    }.onChange(of: value) { _ in copyCount = 0 }
  }

  private func copy() {
    Clipboard.shared.writeTextAsync(value) { success in
      guard success else { return }
      Task { @MainActor in
        copyCount &+= 1
        onCopy?()
      }
    }
  }
}
