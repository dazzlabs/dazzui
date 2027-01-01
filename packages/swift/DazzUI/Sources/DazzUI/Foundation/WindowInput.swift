import NativeAPI
import SwiftUI

/// Read modifiers at the time of the action, including during a drag.
@MainActor
struct WindowInput: DynamicProperty {
  @Environment(\.dazzWindow) private var window

  static var focusedWindow: NativeAPI.Window? {
    let manager = WindowManager.shared
    if let current = manager.getCurrent(), current.isFocused { return current }
    return manager.getAll().first(where: \.isFocused)
  }

  var modifiers: ModifierKey {
    ModifierKey(rawValue: (window ?? Self.focusedWindow)?.currentModifiers ?? 0)
  }
}

extension SwiftUI.View {
  @ViewBuilder
  func resizeCursor(horizontal: Bool, active: Bool) -> some SwiftUI.View {
    #if os(macOS)
      if #available(macOS 15.0, *) {
        // Keep the cursor region on the handle. Two adjacent sidebars must
        // never save and restore one another's window-wide resize cursor.
        pointerStyle(horizontal ? .columnResize : .rowResize)
      } else {
        modifier(ResizeCursor(horizontal: horizontal, active: active))
      }
    #else
      modifier(ResizeCursor(horizontal: horizontal, active: active))
    #endif
  }
}

/// Scope the cursor to the hovered handle. Keep the wrapper alive while its
/// tracking area is active and release it even when the handle disappears.
private struct ResizeCursor: ViewModifier {
  let horizontal: Bool
  let active: Bool
  @Environment(\.dazzWindow) private var window
  @StateObject private var anchor = HostWindowAnchor()
  @State private var previous: (view: NativeAPI.View, cursor: ViewCursor)?

  func body(content: Content) -> some SwiftUI.View {
    content
      .nativeWindowAnchor(anchor)
      .onChange(of: active) { _ in update() }
      .onChange(of: (window ?? anchor.window)?.id) { _ in update() }
      .onChange(of: horizontal) { _ in update() }
      .onDisappear { reset() }
  }

  private func update() {
    reset()
    guard active, let view = (window ?? anchor.window ?? WindowInput.focusedWindow)?.contentView
    else { return }
    previous = (view, view.cursor)
    view.setCursor(horizontal ? .resizeHorizontal : .resizeVertical)
  }

  private func reset() {
    guard let previous else { return }
    previous.view.setCursor(previous.cursor)
    previous.view.dispose()
    self.previous = nil
  }
}

/// Let the input method handle candidate selection before editing commands.
enum EditorCommand: Equatable {
  case submit, metaSubmit, cancel, erase, up, down, tab, backtab, insertTab, paste, copy, selectAll

  init?(_ action: RecordedShortcutAction, composing: Bool) {
    guard !composing else { return nil }
    switch action {
    case .cancel:
      self = .cancel
    case .clear:
      self = .erase
    case .recorded(let key):
      let mods = key.modifiers.intersection([.meta, .alt, .shift, .ctrl])
      switch key.key {
      case "return", "enter":
        if mods.isEmpty {
          self = .submit
        } else if mods == .meta || mods == .ctrl {
          self = .metaSubmit
        } else {
          return nil
        }
      case "up" where mods.isEmpty:
        self = .up
      case "down" where mods.isEmpty:
        self = .down
      case "tab":
        if mods.isEmpty {
          self = .tab
        } else if mods == .shift {
          self = .backtab
        } else if mods == .alt {
          self = .insertTab
        } else {
          return nil
        }
      case "backtab" where mods.isEmpty || mods == .shift:
        self = .backtab
      case "v" where mods == .meta || mods == .ctrl
        || mods == [.meta, .shift] || mods == [.ctrl, .shift]
        || mods == [.meta, .alt, .shift]:
        self = .paste
      case "c" where mods == .meta || mods == .ctrl:
        self = .copy
      case "a" where mods == .meta || mods == .ctrl:
        self = .selectAll
      default:
        return nil
      }
    case .other(_, let keyDown, let modifiers, let characters):
      guard keyDown else { return nil }
      let mods = modifiers.intersection([.meta, .alt, .shift, .ctrl])
      if characters == "\u{19}", mods.isEmpty || mods == .shift {
        self = .backtab
      } else if characters == "\u{16}", mods == .ctrl || mods == [.ctrl, .shift] {
        self = .paste
      } else if characters == "\u{03}", mods == .ctrl {
        self = .copy
      } else if characters == "\u{01}", mods == .ctrl {
        self = .selectAll
      } else {
        return nil
      }
    }
  }
}

extension SwiftUI.View {
  func editorCommands(
    active: Bool,
    composing: Binding<Bool>? = nil,
    handle: @escaping (EditorCommand) -> Bool
  ) -> AnyView {
    AnyView(
      background {
        if active {
          EditorCommandListener(composing: composing, handle: handle)
        }
      }
    )
  }
}

@MainActor
private final class EditorWindowObserver: ObservableObject {
  var action: ((EditorCommand) -> Bool)?
  var onComposingChange: ((Bool) -> Void)?

  private var observedWindow: NativeAPI.Window?
  private var observedView: NativeAPI.View?
  private var viewListenerId: ListenerId?
  private var windowListenerId: ListenerId?
  private var compositionTimer: RunLoopTimer?
  private var syncPending = false
  private var lastComposing = false

  func start(in target: NativeAPI.Window?, tracksComposing: Bool) {
    stop(resetComposing: false)
    guard let target else {
      publishComposing(false)
      return
    }
    observedWindow = target
    if let contentView = target.contentView {
      observedView = contentView
      viewListenerId = contentView.addListener { [weak self] event in
        guard let self else { return }
        switch event {
        case .textViewPasteRequested(_, let request):
          guard !target.isTextComposing, self.action?(.paste) == true else { return }
          _ = request?.cancel()
        case .key, .textFieldChanged, .textViewChanged, .focused, .blurred:
          if tracksComposing {
            self.scheduleComposingSync()
          }
        default:
          break
        }
      }
    }
    windowListenerId = target.addListener { [weak self] event in
      guard let self else { return }
      switch event {
      case .blurred, .resignedKey, .closed:
        self.publishComposing(false)
      default:
        break
      }
    }
    if tracksComposing {
      publishComposing(target.isTextComposing)
    }
  }

  func stop(resetComposing: Bool = true) {
    compositionTimer?.invalidate()
    compositionTimer = nil
    syncPending = false
    if let id = viewListenerId {
      _ = observedView?.removeListener(id)
      viewListenerId = nil
    }
    if let view = observedView {
      observedView = nil
      view.dispose()
    }
    if let id = windowListenerId {
      _ = observedWindow?.removeListener(id)
      windowListenerId = nil
    }
    observedWindow = nil
    if resetComposing {
      publishComposing(false)
    }
  }

  func scheduleComposingSync() {
    guard onComposingChange != nil, let target = observedWindow else { return }
    publishComposing(target.isTextComposing)
    guard !syncPending else { return }
    syncPending = true
    Task { @MainActor [weak self] in
      guard let self else { return }
      self.syncPending = false
      guard let window = self.observedWindow else { return }
      self.publishComposing(window.isTextComposing)
    }
  }

  private func publishComposing(_ composing: Bool) {
    if composing != lastComposing {
      lastComposing = composing
      onComposingChange?(composing)
    }
    if composing {
      if compositionTimer == nil, onComposingChange != nil {
        compositionTimer = RunLoopTimer(milliseconds: 100) { [weak self] in
          guard let self, let window = self.observedWindow else { return }
          self.publishComposing(window.isTextComposing)
        }
      }
    } else if let timer = compositionTimer {
      timer.invalidate()
      compositionTimer = nil
    }
  }

  deinit {
    if let id = viewListenerId {
      _ = observedView?.removeListener(id)
    }
    observedView?.dispose()
    if let id = windowListenerId {
      _ = observedWindow?.removeListener(id)
    }
  }
}

private struct EditorCommandListener: SwiftUI.View {
  let composing: Binding<Bool>?
  let handle: (EditorCommand) -> Bool
  @Environment(\.dazzWindow) private var window
  @StateObject private var host = HostWindowAnchor()
  @StateObject private var recorder = WindowShortcutRecorder()
  @StateObject private var observer = EditorWindowObserver()

  var body: some SwiftUI.View {
    let target = host.window ?? window
    let _ = observer.action = handle
    let _ = observer.onComposingChange = composing.map { binding in
      { value in
        if binding.wrappedValue != value {
          binding.wrappedValue = value
        }
      }
    }
    SwiftUI.Color.clear
      .nativeWindowAnchor(host)
      .onAppear { listen(in: target ?? host.window ?? WindowInput.focusedWindow) }
      .onChange(of: target?.id) { _ in listen(in: target) }
      .onDisappear {
        recorder.stop()
        observer.stop()
        observer.action = nil
        observer.onComposingChange = nil
      }
  }

  private func listen(in target: NativeAPI.Window?) {
    guard let target else {
      recorder.stop()
      observer.stop()
      return
    }
    let tracksComposing = composing != nil
    observer.start(in: target, tracksComposing: tracksComposing)
    recorder.start(in: target, stopOnBlur: false) { [weak observer] action in
      let isComposing = target.isTextComposing
      if tracksComposing {
        observer?.scheduleComposingSync()
      }
      guard let command = EditorCommand(action, composing: isComposing),
        observer?.action?(command) == true
      else { return .passThrough }
      return .consume
    }
  }
}
