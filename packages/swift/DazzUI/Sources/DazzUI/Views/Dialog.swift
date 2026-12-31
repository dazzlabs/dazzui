import NativeAPI
import SwiftUI

/// A dialog's edge colour. `danger` is the only deviation the sheet allows
/// itself — a destructive confirmation earns a tinted rule, nothing more.
public enum DialogTone: String, CaseIterable, Sendable {
  case `default`
  case danger
}

/// The sheet a modal form or a confirmation is built in.
///
/// It takes the window corner and the popover shadow rather than a panel's,
/// because a dialog is a window that floats rather than a panel that hovers at
/// the window's own elevation.
///
/// The React sheet lets its body scroll while the header and footer stay put.
/// Here that is the host's call: `ScrollView` is greedy along its axis, so
/// wrapping ``DialogBody`` in one unconditionally would make every dialog grow
/// to its maximum height — the opposite of what the CSS does. A body that
/// genuinely overflows puts a `ScrollView` inside its own content.
public struct Dialog<Content: SwiftUI.View>: SwiftUI.View {
  /// Overrides the token width for a sheet that needs more or less room.
  public var width: CGFloat?
  /// Optional fixed height for dialogs with internally scrolling layouts.
  public var height: CGFloat?
  public var tone: DialogTone
  /// Optional Escape-to-dismiss handler invoked on cancel command.
  public var onDismiss: (() -> Void)?
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme

  public init(
    width: CGFloat? = nil,
    height: CGFloat? = nil,
    tone: DialogTone = .default,
    onDismiss: (() -> Void)? = nil,
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.width = width
    self.height = height
    self.tone = tone
    self.onDismiss = onDismiss
    self.content = content
  }

  public var body: some SwiftUI.View {
    let vars = theme.vars
    let box = VStack(spacing: 0) {
      content()
    }
    .frame(width: width ?? vars.dialogWidth, height: height)
    .background(vars.colorSurfaceOverlay)
    .clipShape(RoundedRectangle(cornerRadius: vars.frameWindowRadius, style: .circular))
    .border(border, width: vars.strokeHairline, cornerRadius: vars.frameWindowRadius)
    .tokenShadow(vars.shadowLg)
    .accessibilityAddTraits(.isModal)

    if let onDismiss {
      #if os(macOS)
        box.onExitCommand { onDismiss() }
      #else
        box.background {
          SwiftUI.Button("") { onDismiss() }
            .keyboardShortcut(.cancelAction)
            .opacity(0)
            .frame(width: 0, height: 0)
            .accessibilityHidden(true)
        }
      #endif
    } else {
      box
    }
  }

  private var border: SwiftUI.Color {
    guard tone == .danger else { return theme.vars.colorBorderStrong }
    // The CSS states this wash inline rather than as a token: a third of the
    // danger ramp's action step, which reads as a warning at a hairline
    // without the sheet gaining a red frame.
    return theme.vars.colorDanger[600].opacity(dangerEdgeAlpha)
  }

  private let dangerEdgeAlpha: CGFloat = 0.34
}

/// The chrome above the body: an optional leading visual (icon or thumbnail),
/// a title, an optional subtitle (proportional or monospaced), and an optional
/// accessory view.
public struct DialogHeader<Leading: SwiftUI.View, Accessory: SwiftUI.View>: SwiftUI.View {
  public var title: String
  public var subtitle: String?
  /// Renders `subtitle` in the monospaced code face (for IDs, addresses, paths).
  public var monoSubtitle: Bool
  /// Optional leading view (thumbnail, avatar, or glyph) beside the title stack.
  public var leading: (() -> Leading)?
  @ViewBuilder public var accessory: () -> Accessory

  @Environment(\.theme) private var theme

  public init(
    title: String,
    subtitle: String? = nil,
    monoSubtitle: Bool = false,
    @ViewBuilder leading: @escaping () -> Leading,
    @ViewBuilder accessory: @escaping () -> Accessory
  ) {
    self.title = title
    self.subtitle = subtitle
    self.monoSubtitle = monoSubtitle
    self.leading = leading
    self.accessory = accessory
  }

  init(
    title: String,
    subtitle: String?,
    monoSubtitle: Bool,
    leadingBuilder: (() -> Leading)?,
    accessory: @escaping () -> Accessory
  ) {
    self.title = title
    self.subtitle = subtitle
    self.monoSubtitle = monoSubtitle
    self.leading = leadingBuilder
    self.accessory = accessory
  }

  public var body: some SwiftUI.View {
    let vars = theme.vars

    Group {
      if let leading {
        HStack(alignment: .center, spacing: vars.spacing35) {
          leading()
          titleStack(vars: vars)
          Spacer(minLength: 0)
          accessory()
        }
      } else {
        VStack(alignment: .leading, spacing: vars.spacing1) {
          titleStack(vars: vars)
          accessory()
        }
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    // Floored so a subtitle-less header still balances the footer.
    .padding(.vertical, vars.spacing3)
    .padding(.horizontal, vars.spacing5)
    .frame(minHeight: vars.spacing11)
    .rule(vars.colorBorder, edge: .bottom, width: vars.strokeHairline)
  }

  @ViewBuilder
  private func titleStack(vars: ThemeVariables) -> some SwiftUI.View {
    VStack(alignment: .leading, spacing: vars.spacing1) {
      Text(title)
        // The title takes the label's weight at the title face's size, and
        // tightens a hundredth of an em the way a heading is set.
        .font(.system(size: vars.titleSmall.size, weight: .bold))
        .tracking(titleTracking * vars.titleSmall.size)
        .foregroundStyle(vars.colorContent)
      if let subtitle {
        if monoSubtitle {
          Text(subtitle)
            .font(vars.codeFont(size: vars.captionSmall.size))
            .foregroundStyle(vars.colorContentSubtle)
        } else {
          Text(subtitle)
            .font(vars.captionSmall.font)
            .lineBox(vars.captionSmall)
            .foregroundStyle(vars.colorContentSubtle)
        }
      }
    }
  }

  /// The CSS `letter-spacing: -0.01em`, which is a ratio of the face rather
  /// than a length, so it is stated the same way here.
  private let titleTracking: CGFloat = -0.01
}

public extension DialogHeader where Leading == EmptyView {
  /// A header with a title, optional subtitle, and trailing/below accessory.
  init(
    title: String,
    subtitle: String? = nil,
    monoSubtitle: Bool = false,
    @ViewBuilder accessory: @escaping () -> Accessory
  ) {
    self.init(
      title: title,
      subtitle: subtitle,
      monoSubtitle: monoSubtitle,
      leadingBuilder: nil,
      accessory: accessory
    )
  }
}

public extension DialogHeader where Accessory == EmptyView {
  /// A header with a leading view, title, and optional subtitle.
  init(
    _ title: String,
    subtitle: String? = nil,
    monoSubtitle: Bool = false,
    @ViewBuilder leading: @escaping () -> Leading
  ) {
    self.init(
      title: title,
      subtitle: subtitle,
      monoSubtitle: monoSubtitle,
      leadingBuilder: leading,
      accessory: { EmptyView() }
    )
  }
}

public extension DialogHeader where Leading == EmptyView, Accessory == EmptyView {
  /// A header that is only its title and subtitle.
  init(_ title: String, subtitle: String? = nil, monoSubtitle: Bool = false) {
    self.init(
      title: title,
      subtitle: subtitle,
      monoSubtitle: monoSubtitle,
      leadingBuilder: nil,
      accessory: { EmptyView() }
    )
  }
}

/// The dialog's content.
///
/// It pads a step and a half — deeper than the chrome above and below it — so
/// the content sits clear of both rules rather than level with their text.
public struct DialogBody<Content: SwiftUI.View>: SwiftUI.View {
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme

  public init(@ViewBuilder content: @escaping () -> Content) {
    self.content = content
  }

  public var body: some SwiftUI.View {
    let vars = theme.vars

    VStack(alignment: .leading, spacing: vars.spacing4) {
      content()
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(.vertical, vars.spacing4 + vars.spacing05)
    .padding(.horizontal, vars.spacing5)
  }
}

/// The chrome below the body — a row of controls on the window's bar fill.
public struct DialogFooter<Content: SwiftUI.View>: SwiftUI.View {
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme

  public init(@ViewBuilder content: @escaping () -> Content) {
    self.content = content
  }

  public var body: some SwiftUI.View {
    let vars = theme.vars

    // The actions sit at the trailing edge, the confirming one last.
    HStack(spacing: vars.spacing2) {
      content()
    }
    .frame(maxWidth: .infinity, alignment: .trailing)
    .padding(.vertical, vars.spacing3)
    .padding(.horizontal, vars.spacing5)
    .background(vars.colorSurfaceChrome)
    .rule(vars.colorBorder, edge: .top, width: vars.strokeHairline)
  }
}

/// The dimmed backdrop a ``Dialog`` is centred in.
///
/// Covers the full surface it is placed on and increases backdrop opacity when
/// Reduce Transparency is enabled so the dialog remains clearly separated
/// without relying on translucency.
public struct DialogScrim<Content: SwiftUI.View>: SwiftUI.View {
  @ViewBuilder public var content: () -> Content

  @Environment(\.theme) private var theme
  @Environment(\.accessibilityDisplayPreferences) private var accessibilityPreferences
  @Environment(\.accessibilityReduceTransparency) private var systemReduceTransparency

  public init(@ViewBuilder content: @escaping () -> Content) {
    self.content = content
  }

  internal static func resolvedOpacity(
    baseAlpha: Double,
    reduceTransparency: Bool
  ) -> Double {
    let clampedBase = baseAlpha.isFinite ? min(1, max(0, baseAlpha)) : 0.25
    guard reduceTransparency else { return clampedBase }
    return min(1, max(clampedBase, 0.68))
  }

  private var reduceTransparency: Bool {
    accessibilityPreferences.reduceTransparency || systemReduceTransparency
  }

  public var body: some SwiftUI.View {
    let vars = theme.vars
    let opacity = Self.resolvedOpacity(
      baseAlpha: Double(vars.dialogScrimAlpha),
      reduceTransparency: reduceTransparency
    )

    ZStack {
      content()
        .padding(vars.spacing6)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(
      vars.dialogScrimColor
        .opacity(opacity)
        .ignoresSafeArea()
    )
  }
}

// MARK: - Declarative Window Dialog Host

/// Preference payload describing a declaratively presented modal dialog.
///
/// Identity follows `id` (and `dismissible`) so updating fields inside an open
/// sheet preserves its SwiftUI view state while switching items replaces it.
internal struct DialogSheetPresentation: Equatable {
  let id: AnyHashable
  let dismissible: Bool
  let onDismiss: () -> Void
  let content: AnyView

  static func == (lhs: Self, rhs: Self) -> Bool {
    lhs.id == rhs.id && lhs.dismissible == rhs.dismissible
  }
}

internal struct DialogSheetPreferenceKey: PreferenceKey {
  static var defaultValue: DialogSheetPresentation? { nil }

  /// One active dialog at a time: the first descendant that raised one wins.
  static func reduce(
    value: inout DialogSheetPresentation?,
    nextValue: () -> DialogSheetPresentation?
  ) {
    if value == nil {
      value = nextValue()
    }
  }
}

public extension SwiftUI.View {
  /// Presents a centered modal dialog over the nearest `.dialogHost()` ancestor
  /// whenever `item` is non-nil.
  ///
  /// The host automatically captures and restores window focus through
  /// ``ModalFocusRestorer``, renders a `reduceTransparency`-aware
  /// ``DialogScrim``, disables background interaction, injects `\.closeOverlay`,
  /// and dismisses on `Escape` or scrim tap when `dismissible` is `true`.
  func dialogSheet<Item: Identifiable, Sheet: SwiftUI.View>(
    item: Binding<Item?>,
    dismissible: Bool = true,
    @ViewBuilder content: @escaping (Item) -> Sheet
  ) -> some SwiftUI.View {
    // Read the binding eagerly during body evaluation so SwiftUI registers a
    // dependency on the presenting view's state.
    let requested = item.wrappedValue.map { value in
      DialogSheetPresentation(
        id: AnyHashable(value.id),
        dismissible: dismissible,
        onDismiss: { item.wrappedValue = nil },
        content: AnyView(content(value))
      )
    }
    return transformPreference(DialogSheetPreferenceKey.self) { presentation in
      if let requested {
        presentation = requested
      }
    }
  }

  /// Presents a centered modal dialog over the nearest `.dialogHost()` ancestor
  /// while `isPresented` is `true`.
  func dialogSheet<Sheet: SwiftUI.View>(
    isPresented: Binding<Bool>,
    dismissible: Bool = true,
    @ViewBuilder content: @escaping () -> Sheet
  ) -> some SwiftUI.View {
    modifier(
      DialogSheetBoolModifier(
        isPresented: isPresented,
        dismissible: dismissible,
        sheetContent: content
      )
    )
  }

  /// Hosts modal dialogs raised by descendant `.dialogSheet(...)` modifiers.
  ///
  /// Attach once at the window root so sheets center over the entire window
  /// rather than the pane that requested them.
  func dialogHost() -> some SwiftUI.View {
    modifier(DialogHostModifier())
  }

  /// Presents a window-scoped modal dialog directly over this view on a
  /// ``DialogScrim`` without requiring a separate `.overlayHost()` ancestor.
  ///
  /// Clicking the scrim or pressing Escape dismisses the dialog when
  /// `dismissible` is true, and `\.closeOverlay` is injected into `content`.
  func windowDialog<Panel: SwiftUI.View>(
    isPresented: Binding<Bool>,
    dismissible: Bool = true,
    @ViewBuilder content: @escaping () -> Panel
  ) -> some SwiftUI.View {
    modifier(
      WindowDialogModifier(
        isPresented: isPresented,
        dismissible: dismissible,
        panel: content
      )
    )
  }

  /// Presents a window-scoped modal dialog whenever `item` is non-nil.
  func windowDialog<Item: Identifiable, Panel: SwiftUI.View>(
    item: Binding<Item?>,
    dismissible: Bool = true,
    @ViewBuilder content: @escaping (Item) -> Panel
  ) -> some SwiftUI.View {
    let presented = Binding<Bool>(
      get: { item.wrappedValue != nil },
      set: { if !$0 { item.wrappedValue = nil } }
    )
    return windowDialog(isPresented: presented, dismissible: dismissible) {
      if let value = item.wrappedValue {
        content(value)
      }
    }
  }
}

private struct DialogSheetBoolModifier<Sheet: SwiftUI.View>: ViewModifier {
  @Binding var isPresented: Bool
  let dismissible: Bool
  @ViewBuilder let sheetContent: () -> Sheet
  @State private var presentationID = UUID()

  func body(content: Content) -> some SwiftUI.View {
    let requested: DialogSheetPresentation? =
      isPresented
      ? DialogSheetPresentation(
        id: AnyHashable(presentationID),
        dismissible: dismissible,
        onDismiss: { isPresented = false },
        content: AnyView(sheetContent())
      )
      : nil
    return content.transformPreference(DialogSheetPreferenceKey.self) { presentation in
      if let requested {
        presentation = requested
      }
    }
  }
}

private struct DialogHostModifier: ViewModifier {
  @Environment(\.accessibilityDisplayPreferences) private var accessibilityPreferences
  @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
  @Environment(\.dazzWindow) private var envWindow
  @StateObject private var hostAnchor = HostWindowAnchor()
  @StateObject private var escapeRecorder = WindowShortcutRecorder()
  @State private var focusRestorer = ModalFocusRestorer()
  @State private var hasActiveDialog = false
  @State private var activeDismiss: (() -> Void)?

  private var reduceMotion: Bool {
    accessibilityPreferences.reduceMotion || systemReduceMotion
  }

  private var targetWindow: NativeAPI.Window? {
    envWindow ?? hostAnchor.window ?? WindowInput.focusedWindow
  }

  func body(content: Content) -> some SwiftUI.View {
    content
      .nativeWindowAnchor(hostAnchor)
      .disabled(hasActiveDialog)
      .allowsHitTesting(!hasActiveDialog)
      .accessibilityHidden(hasActiveDialog)
      .onPreferenceChange(DialogSheetPreferenceKey.self) { presentation in
        syncPresentation(presentation)
      }
      .onDisappear {
        escapeRecorder.stop()
        activeDismiss = nil
        if hasActiveDialog {
          hasActiveDialog = false
          focusRestorer.restoreFocus()
        }
      }
      .overlayPreferenceValue(DialogSheetPreferenceKey.self) { presentation in
        if let presentation {
          let close = presentation.onDismiss
          let layer = DialogScrim {
            ZStack {
              SwiftUI.Color.clear
                .contentShape(Rectangle())
                .onTapGesture {
                  if presentation.dismissible {
                    close()
                  }
                }
              presentation.content
            }
          }
          .environment(\.closeOverlay, CloseOverlayAction(close))
          .ignoresSafeArea()
          .transition(reduceMotion ? .identity : .opacity)

          #if os(macOS)
            layer.onExitCommand {
              if presentation.dismissible {
                close()
              }
            }
          #else
            layer.background {
              if presentation.dismissible {
                SwiftUI.Button("") { close() }
                  .keyboardShortcut(.cancelAction)
                  .opacity(0)
                  .frame(width: 0, height: 0)
                  .accessibilityHidden(true)
              }
            }
          #endif
        }
      }
  }

  private func syncPresentation(_ presentation: DialogSheetPresentation?) {
    let isOpen = presentation != nil
    let wasOpen = hasActiveDialog
    activeDismiss = presentation?.onDismiss

    if isOpen != wasOpen {
      hasActiveDialog = isOpen
      if isOpen {
        focusRestorer.captureAndClearFocus(in: targetWindow)
      } else {
        focusRestorer.restoreFocus()
      }
    }

    guard let presentation, presentation.dismissible, let window = targetWindow else {
      escapeRecorder.stop()
      return
    }

    escapeRecorder.start(in: window, stopOnBlur: false) { action in
      guard case .cancel = action else { return .passThrough }
      guard !window.isTextComposing else { return .passThrough }
      activeDismiss?()
      return .consume
    }
  }
}

private struct WindowDialogModifier<Panel: SwiftUI.View>: ViewModifier {
  @Binding var isPresented: Bool
  let dismissible: Bool
  @ViewBuilder let panel: () -> Panel

  @Environment(\.overlayStack) private var overlayStack
  @Environment(\.theme) private var theme

  func body(content: Content) -> some SwiftUI.View {
    if overlayStack != nil {
      content.dialog(isPresented: $isPresented, dismissible: dismissible, content: panel)
    } else {
      content.overlay {
        if isPresented {
          let close = { isPresented = false }
          let dialogLayer = DialogScrim {
            ZStack {
              SwiftUI.Color.clear
                .contentShape(Rectangle())
                .onTapGesture { if dismissible { close() } }
              panel()
            }
          }
          .environment(\.closeOverlay, CloseOverlayAction(close))
          .transition(.opacity)

          #if os(macOS)
            dialogLayer.onExitCommand { if dismissible { close() } }
          #else
            dialogLayer.background {
              if dismissible {
                SwiftUI.Button("") { close() }
                  .keyboardShortcut(.cancelAction)
                  .opacity(0)
                  .frame(width: 0, height: 0)
                  .accessibilityHidden(true)
              }
            }
          #endif
        }
      }
      .animation(theme.vars.motion, value: isPresented)
    }
  }
}
