#if DAZZ_PROBE_ARKUI || (canImport(SwiftArkUI) && !canImport(SwiftUI))
import SwiftArkUI

private struct ArkUISheetHost<Base: View, SheetContent: View>: View {
  let base: Base
  @Binding var isPresented: Bool
  let presentationToken: Int
  let title: String?
  let detent: SheetDetent
  let isDismissDisabled: Bool
  let scrollable: Bool
  let closeAction: SheetAction?
  let confirmAction: SheetAction?
  let onDismiss: (() -> Void)?
  let sheetContent: () -> SheetContent

  private var hasHeaderActions: Bool {
    closeAction != nil || confirmAction != nil
  }

  var body: some View {
    SwiftArkUI.Sheet(
      isPresented: isPresented,
      presentationToken: presentationToken,
      detent: detent.isLargeEquivalent ? .large : .medium,
      title: title,
      onDismiss: {
        guard !isDismissDisabled else { return }
        if let onDismiss { onDismiss() } else { isPresented = false }
      },
      sheetContent: {
        ArkUIScoped({ $0.insideList = false }) {
          if scrollable {
            SwiftArkUI.Column(space: 12, alignItems: .start, modifier: .empty.widthPercent(100)) {
              if hasHeaderActions {
                actionRow
              }
              sheetContent()
            }
          } else {
            if hasHeaderActions {
              actionRow
            }
            sheetContent()
          }
        }
      },
      content: {
        base
      }
    )
  }

  private var actionRow: some ArkUIElement {
    let context = ArkUIRenderContext.current
    return SwiftArkUI.Row(alignItems: .center, modifier: .empty.widthPercent(100)) {
      if let closeAction {
        SwiftArkUI.Button(
          closeAction.title,
          buttonStyle: .textual,
          fontColor: context.scheme.fontPrimary,
          enabled: closeAction.isEnabled,
          onClick: {
            if closeAction.isEnabled { closeAction.action() }
          }
        )
      }
      SwiftArkUI.Blank()
      if let confirmAction {
        SwiftArkUI.Button(
          confirmAction.title,
          buttonStyle: .emphasized,
          fontColor: context.scheme.fontOnPrimary,
          enabled: confirmAction.isEnabled,
          onClick: {
            if confirmAction.isEnabled { confirmAction.action() }
          }
        )
      }
    }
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
    detent: SheetDetent = .medium,
    detents: [SheetDetent]? = nil,
    dragIndicator: SheetDragIndicator = .automatic,
    isDismissDisabled: Bool = false,
    scrollable: Bool = true,
    closeAction: SheetAction? = nil,
    confirmAction: SheetAction? = nil,
    onDismiss: (() -> Void)? = nil,
    @ViewBuilder content: @escaping () -> SheetContent
  ) -> some View {
    let initialDetent = resolveMobileSheetInitialDetent(detent: detent, detents: detents)
    _ = dragIndicator
    return ArkUISheetHost(
      base: self,
      isPresented: isPresented,
      presentationToken: presentationToken,
      title: title,
      detent: initialDetent,
      isDismissDisabled: isDismissDisabled,
      scrollable: scrollable,
      closeAction: closeAction,
      confirmAction: confirmAction,
      onDismiss: onDismiss,
      sheetContent: content
    )
  }

  func mobileSheet<Item: Identifiable, SheetContent: View>(
    item: Binding<Item?>,
    presentationToken: Int = 0,
    title: String? = nil,
    detent: SheetDetent = .medium,
    detents: [SheetDetent]? = nil,
    dragIndicator: SheetDragIndicator = .automatic,
    isDismissDisabled: Bool = false,
    scrollable: Bool = true,
    closeAction: SheetAction? = nil,
    confirmAction: SheetAction? = nil,
    onDismiss: (() -> Void)? = nil,
    @ViewBuilder content: @escaping (Item) -> SheetContent
  ) -> some View {
    let presented = Binding<Bool>(
      get: { item.wrappedValue != nil },
      set: { next in
        guard !next, !isDismissDisabled else { return }
        item.wrappedValue = nil
      }
    )
    return mobileSheet(
      isPresented: presented,
      presentationToken: presentationToken,
      title: title,
      detent: detent,
      detents: detents,
      dragIndicator: dragIndicator,
      isDismissDisabled: isDismissDisabled,
      scrollable: scrollable,
      closeAction: closeAction,
      confirmAction: confirmAction,
      onDismiss: {
        item.wrappedValue = nil
        onDismiss?()
      }
    ) {
      if let value = item.wrappedValue {
        content(value)
      }
    }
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
