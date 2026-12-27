#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

private struct ArkUISheetHost<Base: View, SheetContent: View>: View {
  let base: Base
  @Binding var isPresented: Bool
  let presentationToken: Int
  let title: String?
  let detent: MobileSheetDetent
  let onDismiss: (() -> Void)?
  let sheetContent: () -> SheetContent

  var body: some View {
    SwiftArkUI.Sheet(
      isPresented: isPresented,
      presentationToken: presentationToken,
      detent: detent == .large ? .large : .medium,
      title: title,
      onDismiss: {
        if let onDismiss { onDismiss() } else { isPresented = false }
      },
      sheetContent: {
        ArkUIScoped({ $0.insideList = false }) {
          SwiftArkUI.Column(space: 12, alignItems: .start, modifier: .empty.widthPercent(100)) {
            sheetContent()
          }
        }
      },
      content: {
        base
      }
    )
  }
}

private struct ArkUIAlertHost<Base: View>: View {
  let base: Base
  let title: String
  @Binding var isPresented: Bool
  let presentationToken: Int
  let message: String
  let confirmLabel: String
  let dismissLabel: String?
  let isDestructive: Bool
  let onConfirm: () -> Void
  let onDismiss: (() -> Void)?

  var body: some View {
    SwiftArkUI.Stack(alignContent: .topStart, modifier: .empty.widthPercent(100)) {
      base
      SwiftArkUI.AlertDialog(
        isPresented: isPresented,
        presentationToken: presentationToken,
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        dismissLabel: dismissLabel,
        isDestructive: isDestructive,
        onConfirm: onConfirm,
        onDismiss: {
          if let onDismiss { onDismiss() } else { isPresented = false }
        }
      )
    }
  }
}

private struct ArkUIActionSheetHost<Base: View>: View {
  let base: Base
  let title: String?
  @Binding var isPresented: Bool
  let presentationToken: Int
  let message: String
  let items: [String]
  let cancelLabel: String
  let onSelect: (Int) -> Void
  let onDismiss: (() -> Void)?

  var body: some View {
    SwiftArkUI.Stack(alignContent: .topStart, modifier: .empty.widthPercent(100)) {
      base
      SwiftArkUI.ActionSheet(
        isPresented: isPresented,
        presentationToken: presentationToken,
        title: title ?? "Choose Action",
        message: message,
        items: items,
        cancelLabel: cancelLabel,
        onSelect: onSelect,
        onDismiss: {
          if let onDismiss { onDismiss() } else { isPresented = false }
        }
      )
    }
  }
}

public extension View {
  func mobileSheet<SheetContent: View>(
    isPresented: Binding<Bool>,
    presentationToken: Int = 0,
    title: String? = nil,
    detent: MobileSheetDetent = .medium,
    onDismiss: (() -> Void)? = nil,
    @ViewBuilder content: @escaping () -> SheetContent
  ) -> some View {
    ArkUISheetHost(
      base: self,
      isPresented: isPresented,
      presentationToken: presentationToken,
      title: title,
      detent: detent,
      onDismiss: onDismiss,
      sheetContent: content
    )
  }

  func mobileAlert(
    _ title: String,
    isPresented: Binding<Bool>,
    presentationToken: Int = 0,
    message: String,
    confirmLabel: String = "OK",
    dismissLabel: String? = nil,
    isDestructive: Bool = false,
    onConfirm: @escaping () -> Void,
    onDismiss: (() -> Void)? = nil
  ) -> some View {
    ArkUIAlertHost(
      base: self,
      title: title,
      isPresented: isPresented,
      presentationToken: presentationToken,
      message: message,
      confirmLabel: confirmLabel,
      dismissLabel: dismissLabel,
      isDestructive: isDestructive,
      onConfirm: onConfirm,
      onDismiss: onDismiss
    )
  }

  func mobileActionSheet(
    _ title: String?,
    isPresented: Binding<Bool>,
    presentationToken: Int = 0,
    message: String = "",
    items: [String],
    destructiveIndex: Int = -1,
    cancelLabel: String = "Cancel",
    onSelect: @escaping (Int) -> Void,
    onDismiss: (() -> Void)? = nil
  ) -> some View {
    ArkUIActionSheetHost(
      base: self,
      title: title,
      isPresented: isPresented,
      presentationToken: presentationToken,
      message: message,
      items: items,
      cancelLabel: cancelLabel,
      onSelect: onSelect,
      onDismiss: onDismiss
    )
  }
}
#endif
