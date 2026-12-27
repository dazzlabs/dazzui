#if DAZZ_PROBE_COMPOSE || (canImport(SwiftCompose) && !canImport(SwiftUI))
import SwiftCompose

private struct ComposeSheetHost<Base: View, SheetContent: View>: View {
  let base: Base
  @Binding var isPresented: Bool
  let presentationToken: Int
  let title: String?
  let onDismiss: (() -> Void)?
  let sheetContent: () -> SheetContent

  var body: some View {
    SwiftCompose.Box(modifier: .empty.fillMaxSize()) {
      base
      SwiftCompose.ModalBottomSheet(
        isPresented: isPresented,
        presentationToken: presentationToken,
        onDismiss: {
          if let onDismiss { onDismiss() } else { isPresented = false }
        }
      ) {
        ComposeScoped({ $0.insideScrollable = false }) {
          SwiftCompose.Column(verticalSpacing: 12, modifier: .empty.fillMaxWidth().padding(20)) {
            if let title, !title.isEmpty {
              SwiftCompose.Text(title)
            }
            sheetContent()
          }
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
    detent: MobileSheetDetent = .medium,
    onDismiss: (() -> Void)? = nil,
    @ViewBuilder content: @escaping () -> SheetContent
  ) -> some View {
    ComposeSheetHost(
      base: self,
      isPresented: isPresented,
      presentationToken: presentationToken,
      title: title,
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
