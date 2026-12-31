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

private extension SheetDetent {
  var swiftUIDetent: PresentationDetent {
    switch self {
    case .medium:
      return .medium
    case .large:
      return .large
    case .fraction(let value):
      let clamped = value.isFinite ? min(max(value, 0.1), 1.0) : 0.5
      return .fraction(CGFloat(clamped))
    }
  }
}

private extension SheetDragIndicator {
  var swiftUIVisibility: Visibility {
    switch self {
    case .automatic: return .automatic
    case .visible: return .visible
    case .hidden: return .hidden
    }
  }
}

private struct MobileSheetContainer<SheetContent: SwiftUI.View>: SwiftUI.View {
  let title: String?
  let resolvedDetents: [SheetDetent]
  let dragIndicator: SheetDragIndicator
  let isDismissDisabled: Bool
  let scrollable: Bool
  let closeAction: SheetAction?
  let confirmAction: SheetAction?
  let content: () -> SheetContent

  @SwiftUI.State private var selectedDetent: PresentationDetent

  init(
    title: String?,
    initialDetent: SheetDetent,
    resolvedDetents: [SheetDetent],
    dragIndicator: SheetDragIndicator,
    isDismissDisabled: Bool,
    scrollable: Bool,
    closeAction: SheetAction?,
    confirmAction: SheetAction?,
    content: @escaping () -> SheetContent
  ) {
    self.title = title
    self.resolvedDetents = resolvedDetents
    self.dragIndicator = dragIndicator
    self.isDismissDisabled = isDismissDisabled
    self.scrollable = scrollable
    self.closeAction = closeAction
    self.confirmAction = confirmAction
    self.content = content
    self._selectedDetent = SwiftUI.State(initialValue: initialDetent.swiftUIDetent)
  }

  var body: some SwiftUI.View {
    let detentSet = Set(resolvedDetents.map(\.swiftUIDetent))
    let nav = NavigationStack {
      sheetBody
        .environment(\.mobileInsideList, false)
        #if os(iOS)
        .scrollDismissesKeyboard(.interactively)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .navigationTitle(title ?? "")
        .toolbar {
          if let closeAction {
            ToolbarItem(placement: .cancellationAction) {
              closeButton(closeAction)
            }
          }
          if let confirmAction {
            ToolbarItem(placement: .confirmationAction) {
              confirmButton(confirmAction)
            }
          }
        }
    }
    #if os(iOS) || os(macOS)
    .interactiveDismissDisabled(isDismissDisabled)
    .presentationDragIndicator(dragIndicator.swiftUIVisibility)
    #endif

    if resolvedDetents.count > 1 {
      nav.presentationDetents(detentSet, selection: $selectedDetent)
    } else {
      nav.presentationDetents(detentSet)
    }
  }

  @SwiftUI.ViewBuilder
  private var sheetBody: some SwiftUI.View {
    if scrollable {
      ScrollView {
        SwiftUI.VStack(alignment: .leading, spacing: 12) {
          content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
      }
      .mobileScrollEdgeSoft()
    } else {
      content()
    }
  }

  @SwiftUI.ViewBuilder
  private func closeButton(_ close: SheetAction) -> some SwiftUI.View {
    #if (os(iOS) || os(macOS)) && compiler(>=6.2)
    if #available(iOS 26.0, macOS 26.0, *) {
      SwiftUI.Button(role: .close, action: close.action)
        .accessibilityLabel(close.title)
        .disabled(!close.isEnabled)
    } else {
      SwiftUI.Button(close.title, role: .cancel, action: close.action)
        .disabled(!close.isEnabled)
    }
    #else
    SwiftUI.Button(close.title, role: .cancel, action: close.action)
      .disabled(!close.isEnabled)
    #endif
  }

  @SwiftUI.ViewBuilder
  private func confirmButton(_ confirm: SheetAction) -> some SwiftUI.View {
    #if (os(iOS) || os(macOS)) && compiler(>=6.2)
    if #available(iOS 26.0, macOS 26.0, *) {
      SwiftUI.Button(role: .confirm, action: confirm.action)
        .accessibilityLabel(confirm.title)
        .disabled(!confirm.isEnabled)
    } else {
      SwiftUI.Button(confirm.title, action: confirm.action)
        .fontWeight(.semibold)
        .disabled(!confirm.isEnabled)
    }
    #else
    SwiftUI.Button(confirm.title, action: confirm.action)
      .fontWeight(.semibold)
      .disabled(!confirm.isEnabled)
    #endif
  }
}

public extension SwiftUI.View {
  /// Present a cross-platform native modal sheet with detent, drag indicator,
  /// scroll, dismiss-lock, and bar action support.
  func mobileSheet<SheetContent: SwiftUI.View>(
    isPresented: SwiftUI.Binding<Bool>,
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
    @SwiftUI.ViewBuilder content: @escaping () -> SheetContent
  ) -> some SwiftUI.View {
    let dismissAction = onDismiss ?? { isPresented.wrappedValue = false }
    let binding = MobileDialogResponse().binding(
      isPresented: isPresented.wrappedValue,
      onDismiss: {
        guard !isDismissDisabled else { return }
        dismissAction()
      }
    )
    let resolvedDetents = resolveMobileSheetDetents(detent: detent, detents: detents)
    let initialDetent = resolveMobileSheetInitialDetent(detent: detent, detents: detents)
    return self.sheet(isPresented: binding) {
      MobileSheetContainer(
        title: title,
        initialDetent: initialDetent,
        resolvedDetents: resolvedDetents,
        dragIndicator: dragIndicator,
        isDismissDisabled: isDismissDisabled,
        scrollable: scrollable,
        closeAction: closeAction,
        confirmAction: confirmAction,
        content: content
      )
    }
  }

  /// Present a cross-platform native modal sheet bound to an optional identifiable `item`.
  func mobileSheet<Item: Identifiable, SheetContent: SwiftUI.View>(
    item: SwiftUI.Binding<Item?>,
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
    @SwiftUI.ViewBuilder content: @escaping (Item) -> SheetContent
  ) -> some SwiftUI.View {
    let itemBinding = SwiftUI.Binding<Item?>(
      get: { item.wrappedValue },
      set: { next in
        if next == nil && isDismissDisabled { return }
        item.wrappedValue = next
      }
    )
    let resolvedDetents = resolveMobileSheetDetents(detent: detent, detents: detents)
    let initialDetent = resolveMobileSheetInitialDetent(detent: detent, detents: detents)
    return self.sheet(item: itemBinding, onDismiss: onDismiss) { presentedItem in
      MobileSheetContainer(
        title: title,
        initialDetent: initialDetent,
        resolvedDetents: resolvedDetents,
        dragIndicator: dragIndicator,
        isDismissDisabled: isDismissDisabled,
        scrollable: scrollable,
        closeAction: closeAction,
        confirmAction: confirmAction
      ) {
        content(presentedItem)
      }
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
