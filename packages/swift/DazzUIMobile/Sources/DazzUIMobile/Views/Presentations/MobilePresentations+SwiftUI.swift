#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

/// SwiftUI may reset a dialog binding on either side of its button action.
/// Let the explicit choice win over a passive dismissal in the same turn.
@MainActor
final class MobileDialogResponse {
  private var resolved = false

  func choose(_ action: () -> Void) {
    guard !resolved else { return }
    resolved = true
    action()
  }

  func binding(isPresented: Bool, onDismiss: @escaping () -> Void) -> SwiftUI.Binding<Bool> {
    SwiftUI.Binding(get: { isPresented }, set: { next in
      guard isPresented, !next, !self.resolved else { return }
      Task { @MainActor in self.choose(onDismiss) }
    })
  }
}

public extension SwiftUI.View {
  /// Present a cross-platform native modal sheet with detent support.
  func mobileSheet<SheetContent: SwiftUI.View>(
    isPresented: SwiftUI.Binding<Bool>,
    presentationToken: Int = 0,
    title: String? = nil,
    detent: MobileSheetDetent = .medium,
    onDismiss: (() -> Void)? = nil,
    @SwiftUI.ViewBuilder content: @escaping () -> SheetContent
  ) -> some SwiftUI.View {
    let dismissAction = onDismiss ?? { isPresented.wrappedValue = false }
    let binding = MobileDialogResponse().binding(
      isPresented: isPresented.wrappedValue,
      onDismiss: dismissAction
    )
    return self.sheet(isPresented: binding) {
      NavigationStack {
        ScrollView {
          SwiftUI.VStack(alignment: .leading, spacing: 12) {
            content()
          }
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding(16)
        }
        .environment(\.mobileInsideList, false)
        #if os(iOS)
        .scrollDismissesKeyboard(.interactively)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .navigationTitle(title ?? "")
      }
      .presentationDetents([detent == .large ? .large : .medium])
    }
  }

  /// Present a cross-platform native alert dialog.
  func mobileAlert(
    _ title: String,
    isPresented: SwiftUI.Binding<Bool>,
    presentationToken: Int = 0,
    message: String,
    confirmLabel: String = "OK",
    dismissLabel: String? = nil,
    isDestructive: Bool = false,
    onConfirm: @escaping () -> Void,
    onDismiss: (() -> Void)? = nil
  ) -> some SwiftUI.View {
    let dismissAction = onDismiss ?? { isPresented.wrappedValue = false }
    let response = MobileDialogResponse()
    let binding = response.binding(isPresented: isPresented.wrappedValue, onDismiss: dismissAction)
    return self.alert(title, isPresented: binding) {
      if let dismissLabel {
        SwiftUI.Button(dismissLabel, role: .cancel) { response.choose(dismissAction) }
      }
      SwiftUI.Button(confirmLabel, role: isDestructive ? .destructive : nil) {
        response.choose(onConfirm)
      }
    } message: {
      SwiftUI.Text(message)
    }
  }

  /// Present a cross-platform native confirmation action sheet.
  func mobileActionSheet(
    _ title: String?,
    isPresented: SwiftUI.Binding<Bool>,
    presentationToken: Int = 0,
    message: String = "",
    items: [String],
    destructiveIndex: Int = -1,
    cancelLabel: String = "Cancel",
    onSelect: @escaping (Int) -> Void,
    onDismiss: (() -> Void)? = nil
  ) -> some SwiftUI.View {
    let dismissAction = onDismiss ?? { isPresented.wrappedValue = false }
    let response = MobileDialogResponse()
    let binding = response.binding(isPresented: isPresented.wrappedValue, onDismiss: dismissAction)
    return self.confirmationDialog(
      title ?? "",
      isPresented: binding,
      titleVisibility: (title?.isEmpty == false) ? .visible : .hidden
    ) {
      SwiftUI.ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
        SwiftUI.Button(item, role: idx == destructiveIndex ? .destructive : nil) {
          response.choose { onSelect(idx) }
        }
      }
      SwiftUI.Button(cancelLabel, role: .cancel) { response.choose(dismissAction) }
    } message: {
      if !message.isEmpty {
        SwiftUI.Text(message)
      }
    }
  }
}
#endif
