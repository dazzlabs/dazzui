#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

private struct ComposeSheetHost<Base: View, SheetContent: View>: View {
  let base: Base
  @Binding var isPresented: Bool
  let presentationToken: Int
  let title: String?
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
    SwiftCompose.Box(modifier: .empty.fillMaxSize()) {
      base
      SwiftCompose.ModalBottomSheet(
        isPresented: isPresented,
        presentationToken: presentationToken,
        onDismiss: {
          guard !isDismissDisabled else { return }
          if let onDismiss { onDismiss() } else { isPresented = false }
        }
      ) {
        ComposeScoped({ $0.insideScrollable = false }) {
          if scrollable {
            SwiftCompose.Column(verticalSpacing: 12, modifier: .empty.fillMaxWidth().padding(20)) {
              if hasHeaderActions {
                headerRow
              } else if let title, !title.isEmpty {
                SwiftCompose.Text(title)
              }
              sheetContent()
            }
          } else {
            if hasHeaderActions {
              headerRow
            } else if let title, !title.isEmpty {
              SwiftCompose.Text(title, modifier: .empty.padding(horizontal: 20, vertical: 12))
            }
            sheetContent()
          }
        }
      }
    }
  }

  private var headerRow: some ComposeElement {
    SwiftCompose.Row(
      horizontalSpacing: 8,
      verticalAlignment: .centerVertically,
      modifier: .empty.fillMaxWidth().padding(horizontal: scrollable ? 0 : 12, vertical: scrollable ? 0 : 8)
    ) {
      if let closeAction {
        SwiftCompose.Button(
          variant: .text,
          enabled: closeAction.isEnabled,
          onClick: {
            if closeAction.isEnabled { closeAction.action() }
          }
        ) {
          SwiftCompose.Text(closeAction.title)
        }
      }
      if let title, !title.isEmpty {
        SwiftCompose.Text(title, modifier: .empty.weight(1))
      } else {
        SwiftCompose.Spacer(modifier: .empty.weight(1))
      }
      if let confirmAction {
        SwiftCompose.Button(
          variant: .filled,
          enabled: confirmAction.isEnabled,
          onClick: {
            if confirmAction.isEnabled { confirmAction.action() }
          }
        ) {
          SwiftCompose.Text(confirmAction.title)
        }
      }
    }
  }
}

private struct ComposeAlertHost<Base: View>: View {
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
    SwiftCompose.Box(modifier: .empty.fillMaxSize()) {
      base
      SwiftCompose.AlertDialog(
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

private struct ComposeActionSheetHost<Base: View>: View {
  let base: Base
  let title: String?
  @Binding var isPresented: Bool
  let presentationToken: Int
  let items: [String]
  let destructiveIndex: Int
  let cancelLabel: String
  let onSelect: (Int) -> Void
  let onDismiss: (() -> Void)?

  var body: some View {
    SwiftCompose.Box(modifier: .empty.fillMaxSize()) {
      base
      SwiftCompose.ActionSheet(
        isPresented: isPresented,
        presentationToken: presentationToken,
        title: title,
        items: items,
        destructiveIndex: destructiveIndex,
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
    _ = resolveMobileSheetDetents(detent: detent, detents: detents)
    _ = dragIndicator
    return ComposeSheetHost(
      base: self,
      isPresented: isPresented,
      presentationToken: presentationToken,
      title: title,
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
    ComposeAlertHost(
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
    ComposeActionSheetHost(
      base: self,
      title: title,
      isPresented: isPresented,
      presentationToken: presentationToken,
      items: items,
      destructiveIndex: destructiveIndex,
      cancelLabel: cancelLabel,
      onSelect: onSelect,
      onDismiss: onDismiss
    )
  }
}
#endif
