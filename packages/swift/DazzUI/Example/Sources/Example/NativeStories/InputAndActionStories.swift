import DazzUI
import SwiftUI

extension NativeStories {
  // MARK: - ColorPicker

  static let colorPicker = GalleryStory(
    id: "color-picker",
    name: "ColorPicker",
    summary: "Edit the spectrum inline or open a picker from a ColorWell.",
    preview: { ColorPickerDemo(well: true) },
    examples: [
      GalleryExample(title: "Hex and opacity") { ColorPickerDemo() },
      GalleryExample(title: "RGB") { ColorPickerDemo(mode: .rgb) },
      GalleryExample(title: "HSL") { ColorPickerDemo(mode: .hsl) },
      GalleryExample(title: "Opaque") { ColorPickerDemo(alpha: false) },
      GalleryExample(title: "Disabled") { ColorPickerDemo(well: true, enabled: false) },
    ]
  )

  // MARK: - CopyButton

  static let copyButton = GalleryStory(
    id: "copy-button",
    name: "CopyButton",
    summary: "Confirm clipboard writes for a short time.",
    preview: { CopyButton(value: "atlas") },
    examples: [
      GalleryExample(title: "Labeled") { CopyButton(value: "atlas", showLabel: true) },
      GalleryExample(title: "Unavailable") {
        CopyButton(value: "atlas", showLabel: true, enabled: false)
      },
    ]
  )

  // MARK: - DatePicker

  static let datePicker = GalleryStory(
    id: "date-picker",
    name: "DatePicker",
    summary: "Edit a date or time by segment, use the calendar or choose a time with TimePicker.",
    preview: { DatePickerDemo() },
    examples: [
      GalleryExample(title: "Calendar events and quick navigation") { CalendarEventsDemo() },
      GalleryExample(title: "24 hour time") { TimePickerDemo() },
      GalleryExample(title: "12 hour time with seconds") { TimePickerDemo(detailed: true) },
      GalleryExample(title: "Disabled") { DatePickerDemo(enabled: false) },
    ]
  )

  // MARK: - EditableText

  static let editableText = GalleryStory(
    id: "editable-text",
    name: "EditableText",
    summary: "Rename in place, combine fields and scrub numeric values.",
    preview: { EditableTextDemo(doubleClick: false, enabled: true) },
    examples: [
      GalleryExample(title: "Double-click to edit, blur to cancel") {
        EditableTextDemo(doubleClick: true, enabled: true)
      },
      GalleryExample(title: "Disabled") {
        EditableTextDemo(doubleClick: false, enabled: false)
      },
      GalleryExample(title: "With edit icon") {
        EditableTextDemo(doubleClick: false, enabled: true, showEditIcon: true)
      },
      GalleryExample(title: "InputGroup with a method and action") {
        InputGroupRequestDemo(methods: ["GET", "POST"], url: "https://example.org")
          .frame(width: 360)
      },
      GalleryExample(title: "InputGroup with a unit") { InputGroupUnitDemo() },
      GalleryExample(
        title: "Scrubbable NumberField",
        note: "Drag Width. Hold Shift for large steps or Option for fine steps."
      ) {
        ScrubbableNumberDemo()
      },
    ]
  )

  // MARK: - InputGroup

  static let inputGroup = GalleryStory(
    id: "input-group",
    name: "InputGroup",
    summary: "Compose fields, selectors and actions on a shared border.",
    preview: { InputGroupRequestDemo().frame(maxWidth: 380) },
    examples: [
      GalleryExample(title: "Method, URL and action") {
        InputGroupRequestDemo().frame(maxWidth: 380)
      },
      GalleryExample(title: "Field with unit") {
        InputGroupUnitDemo()
      },
      GalleryExample(title: "Field with primary action") {
        InputGroupSearchDemo()
      },
    ]
  )

  // MARK: - PasswordField

  static let passwordField = GalleryStory(
    id: "password-field",
    name: "PasswordField",
    summary: "Secure entry with a disclosure button and a Caps Lock hint.",
    preview: { PasswordFieldDemo() },
    examples: [
      GalleryExample(title: "Empty") { PasswordFieldDemo(secret: "") },
      GalleryExample(title: "Revealed") { PasswordFieldDemo(newPassword: true, visible: true) },
      GalleryExample(title: "Error") { PasswordFieldDemo(state: .error) },
      GalleryExample(title: "Disabled") { PasswordFieldDemo(enabled: false) },
      GalleryExample(title: "Compact") { PasswordFieldDemo(size: .small) },
      GalleryExample(title: "Large") { PasswordFieldDemo(size: .large) },
    ]
  )

  // MARK: - SelectableText

  static let selectableText = GalleryStory(
    id: "selectable-text",
    name: "SelectableText",
    summary: "Read-only selectable prose with custom line height and programmatic Select All.",
    preview: { SelectableTextDemo() },
    examples: [
      GalleryExample(
        title: "Programmatic Select All and custom line height",
        note: "Click Select All to highlight the passage for immediate Cmd/Ctrl+C copy, or drag-select any span."
      ) {
        SelectableTextDemo()
      },
      GalleryExample(title: "Monospaced snippet") {
        SelectableTextDemo(
          sample: "let rgba = theme.vars.colorPrimary[600].srgbComponents(in: .dark)",
          mono: true,
          lineHeight: 22
        )
      },
    ]
  )

  // MARK: - SplitButton

  static let splitButton = GalleryStory(
    id: "split-button",
    name: "SplitButton",
    summary: "Pair a command with a menu or join related actions in a ButtonGroup.",
    preview: { SplitButtonDemo(variant: .filled) },
    examples: [
      GalleryExample(title: "Variants") {
        Flow(spacing: 12, alignment: .center) {
          SplitButtonDemo(variant: .filled)
          SplitButtonDemo(variant: .normal)
          SplitButtonDemo(variant: .outlined)
          SplitButtonDemo(variant: .tinted)
          SplitButtonDemo(variant: .recessed)
          SplitButtonDemo(variant: .plain)
        }
      },
      GalleryExample(title: "Disabled") {
        SplitButtonDemo(variant: .filled, enabled: false)
      },
      GalleryExample(title: "Horizontal") {
        RepositoryCommands(axis: .horizontal)
      },
      GalleryExample(title: "Vertical") {
        RepositoryCommands(axis: .vertical)
      },
      GalleryExample(title: "Loading") { LoadingButtonDemo() },
      GalleryExample(title: "Focusable when disabled") { UnavailableCommandDemo() },
    ]
  )

  // MARK: - TokenField

  static let tokenField = GalleryStory(
    id: "token-field",
    name: "TokenField",
    summary: "Choose multiple labels or paste a list of new ones.",
    preview: { TokenFieldDemo(tokens: ["Design", "Engineering"]) },
    examples: [
      GalleryExample(title: "Choose from the list") { TokenFieldDemo() },
      GalleryExample(title: "Enter or paste labels") {
        TokenFieldDemo(creatable: true, tokens: ["Design"])
      },
      GalleryExample(title: "Expand on focus") {
        TokenFieldDemo(maxVisible: 2, tokens: TokenFieldDemo.teams)
      },
      GalleryExample(title: "Error") { TokenFieldDemo(state: .error, tokens: ["Research"]) },
      GalleryExample(title: "Disabled") {
        TokenFieldDemo(enabled: false, tokens: ["Engineering", "Product"])
      },
    ]
  )

  #if os(macOS) || os(Windows) || os(Linux)
    // MARK: - FileDropzone

    static let fileDropzone = GalleryStory(
      id: "file-dropzone",
      name: "FileDropzone",
      summary: "Choose files with FileTrigger or drag them in. Each FileItem shows progress and can be removed.",
      preview: { FileDropzoneDemo() },
      examples: [
        GalleryExample(title: "Disabled") { FileDropzoneDemo(enabled: false) },
        GalleryExample(title: "Single file") { FileDropzoneDemo(mode: .file) },
        GalleryExample(title: "Directory") { FileDropzoneDemo(mode: .directory) },
        GalleryExample(title: "In progress") { FileItemDemo(progress: 42) },
        GalleryExample(title: "Complete") { FileItemDemo() },
      ]
    )

    // MARK: - FilterBar

    static let filterBar = GalleryStory(
      id: "filter-bar",
      name: "FilterBar",
      summary: "Add, edit and remove conditions inline.",
      preview: { FilterBarDemo() },
      examples: [
        GalleryExample(title: "Start with a field") { FilterBarDemo(filters: []) },
        GalleryExample(title: "Multiple conditions") {
          FilterBarDemo(filters: [
            FilterCondition("Status", "is", "Open"),
            FilterCondition("Priority", "is not", "Low"),
          ])
        },
        GalleryExample(title: "No fields available") { FilterBarDemo(fields: [], filters: []) },
      ]
    )

    // MARK: - FontPicker

    static let fontPicker = GalleryStory(
      id: "font-picker",
      name: "FontPicker",
      summary: "Preview a typeface, weight and size.",
      preview: { FontPickerDemo() },
      examples: [
        GalleryExample(title: "Regular") { FontPickerDemo() },
        GalleryExample(title: "Bold serif") {
          FontPickerDemo(choice: FontChoice(family: "Georgia", size: 18, weight: .bold))
        },
        GalleryExample(title: "No families available") { FontPickerDemo(families: []) },
      ]
    )

    // MARK: - Rating

    static let rating = GalleryStory(
      id: "rating",
      name: "Rating",
      summary: "Choose a score in whole or half stars.",
      preview: { RatingDemo() },
      examples: [
        GalleryExample(title: "Empty") { RatingDemo(score: 0) },
        GalleryExample(title: "Whole stars") { RatingDemo(half: false, score: 3) },
        GalleryExample(title: "Half stars") { RatingDemo() },
        GalleryExample(title: "Read only") { RatingDemo(readOnly: true, score: 4.5) },
        GalleryExample(title: "Disabled") { RatingDemo().disabled(true) },
        GalleryExample(title: "Three levels") { RatingDemo(maximum: 3, half: false, score: 2) },
      ]
    )
  #endif
}

// MARK: - Demo Views

private struct ColorPickerDemo: View {
  let well: Bool
  let alpha: Bool
  let mode: DazzUI.ColorPicker.Mode
  let enabled: Bool
  @State private var color: PickerColor

  init(
    well: Bool = false, alpha: Bool = true, mode: DazzUI.ColorPicker.Mode = .hex,
    enabled: Bool = true
  ) {
    self.well = well
    self.alpha = alpha
    self.mode = mode
    self.enabled = enabled
    _color = State(initialValue: PickerColor(h: 250, s: 0.7, v: 0.95, a: alpha ? 0.75 : 1))
  }

  private static let swatches = [355, 25, 48, 158, 202, 250, 280, 325].map {
    PickerColor(h: Double($0), s: 0.75, v: 0.9)
  }

  var body: some View {
    if well {
      ColorWell(value: $color, alpha: alpha, swatches: Self.swatches, enabled: enabled)
    } else {
      DazzUI.ColorPicker(value: $color, alpha: alpha, swatches: Self.swatches, defaultMode: mode)
    }
  }
}

private enum EventDates {
  static let calendar = Foundation.Calendar(identifier: .gregorian)
  static let start = calendar.date(
    from: DateComponents(year: 2028, month: 2, day: 29, hour: 15, minute: 30, second: 15)
  )!

  static func hasEvent(_ date: Date) -> Bool {
    [6, 13, 20].contains(calendar.component(.day, from: date))
  }
}

private struct DatePickerDemo: View {
  var enabled = true
  @State private var date = EventDates.start

  var body: some View {
    DazzUI.DatePicker(value: $date, enabled: enabled, hasEvent: EventDates.hasEvent)
  }
}

private struct CalendarEventsDemo: View {
  @State private var date: Date? = EventDates.start

  var body: some View {
    DazzUI.Calendar(selection: $date, hasEvent: EventDates.hasEvent)
  }
}

private struct TimePickerDemo: View {
  var detailed = false
  @State private var time = EventDates.start

  var body: some View {
    TimePicker(value: $time, seconds: detailed, hour12: detailed, choices: [540, 720, 930, 1080])
  }
}

private struct EditableTextDemo: View {
  let doubleClick: Bool
  let enabled: Bool
  var showEditIcon: Bool = false
  @State private var value = "Coastline"

  var body: some View {
    EditableText(
      value: $value,
      doubleClick: doubleClick,
      commitOnBlur: !doubleClick,
      enabled: enabled,
      showEditIcon: showEditIcon
    )
    .frame(width: 220)
  }
}

private struct ScrubbableNumberDemo: View {
  @State private var width: Double? = 120

  var body: some View {
    NumberField(
      value: $width,
      minimum: 0,
      maximum: 500,
      unit: "px",
      scrubbable: true,
      scrubLabel: "Width"
    )
    .frame(width: 220)
  }
}

private struct InputGroupRequestDemo: View {
  var methods = ["GET", "POST", "PUT", "DELETE"]
  @State private var method = "GET"
  @State var url = "https://api.example.org/v1/items"
  @State private var sent = false

  var body: some View {
    InputGroup {
      Select(
        options: methods.map { SelectOption(value: $0, label: $0) },
        selection: $method,
        width: .value
      )
      DazzUI.TextField(text: $url, placeholder: "URL")
      DazzUI.Button(sent ? "Sent" : "Send") {
        sent = true
      }
    }
    .onChange(of: method) { _ in sent = false }
    .onChange(of: url) { _ in sent = false }
  }
}

private struct InputGroupUnitDemo: View {
  @State private var timeout = "300"
  @Environment(\.theme) private var theme

  var body: some View {
    InputGroup {
      DazzUI.TextField(text: $timeout, placeholder: "Timeout")
      SwiftUI.Text("ms")
        .font(theme.vars.bodySmall.font)
        .foregroundStyle(theme.vars.colorContentSecondary)
        .padding(.horizontal, theme.vars.spacing25)
    }
    .frame(width: 220)
  }
}

private struct InputGroupSearchDemo: View {
  @State private var query = ""

  var body: some View {
    InputGroup {
      DazzUI.TextField(text: $query, placeholder: "Search packages")
      DazzUI.Button("Clear", variant: .filled) {
        query = ""
      }
    }
    .frame(maxWidth: 320)
  }
}

private struct PasswordFieldDemo: View {
  var size: TextFieldSize = .medium
  var state: TextFieldState = .default
  var enabled = true
  var newPassword = false
  @State var secret = "sample-42"
  @State var visible = false

  var body: some View {
    PasswordField(
      text: $secret, placeholder: "Password", size: size, state: state, enabled: enabled,
      visible: newPassword ? $visible : nil, newPassword: newPassword
    )
    .frame(maxWidth: 300)
  }
}

private struct RepositoryCommands: View {
  let axis: Axis

  var body: some View {
    ButtonGroup(axis, variant: .normal) {
      DazzUI.Button("Pull", variant: .normal) {}
      DazzUI.Button("Push", variant: .normal) {}
      DazzUI.Button("Fetch", variant: .normal) {}
    }
    .accessibilityLabel("Repository")
  }
}

private struct UnavailableCommandDemo: View {
  @FocusState private var focused: Bool

  var body: some View {
    Tooltip("Connect to continue", presented: focused) {
      // Keep keyboard focus on the wrapper while the command remains disabled.
      HStack {
        DazzUI.Button("Publish", enabled: false) {}
      }
      .focusable()
      .focused($focused)
    }
  }
}

private struct SplitButtonDemo: View {
  let variant: ControlVariant
  var enabled = true
  @State private var title = "Send"

  var body: some View {
    SplitButton(
      items: [
        MenuItem("Send later", onSelect: { title = "Scheduled" }),
        MenuItem("Save draft", onSelect: { title = "Saved" }),
      ],
      variant: variant,
      enabled: enabled,
      action: { title = "Sent" }
    ) {
      SwiftUI.Text(title)
    }
  }
}

private struct LoadingButtonDemo: View {
  @State private var loading = false

  var body: some View {
    ButtonGroup {
      DazzUI.Button("Synchronize", loading: loading) {
        loading = true
      }
      DazzUI.Button("Cancel") {
        loading = false
      }
    }
  }
}

private struct TokenFieldDemo: View {
  static let teams = ["Design", "Engineering", "Research", "Product", "Support"]
  var creatable = false
  var maxVisible: Int?
  var state: TextFieldState = .default
  var enabled = true
  @State var tokens: [String] = []

  var body: some View {
    TokenField(
      value: $tokens, options: Self.teams, creatable: creatable, maxVisible: maxVisible,
      placeholder: "Add teams…", state: state, enabled: enabled
    )
    .accessibilityLabel("Teams")
    .frame(maxWidth: 320)
  }
}

#if os(macOS) || os(Windows) || os(Linux)
  private struct FileDropzoneDemo: View {
    enum Mode { case dropzone, file, directory }
    var mode = Mode.dropzone
    var enabled = true
    @State private var files: [String] = []

    var body: some View {
      VStack(spacing: 8) {
        if mode == .dropzone {
          FileDropzone(
            detail: "PNG or JPG · Multiple files",
            picker: FilePicker(multiple: true, extensions: ["png", "jpg"]),
            enabled: enabled
          ) { files = $0 }
        } else {
          FileTrigger(
            mode == .directory ? "Choose folder" : "Choose file",
            picker: FilePicker(directory: mode == .directory)
          ) { files = $0 }
        }
        ForEach(files, id: \.self) { path in
          let file = URL(fileURLWithPath: path)
          FileItem(file.lastPathComponent, size: size(of: file)) {
            files.removeAll { $0 == path }
          }
        }
      }
      .frame(maxWidth: 320)
    }

    private func size(of file: URL) -> String {
      if mode == .directory { return "Folder" }
      guard let bytes = try? file.resourceValues(forKeys: [.fileSizeKey]).fileSize else {
        return ""
      }
      return "\(bytes) B"
    }
  }

  private struct FileItemDemo: View {
    var progress: Double?
    @State private var visible = true

    var body: some View {
      if visible {
        FileItem("Coastline.png", size: "2.4 MB", progress: progress) { visible = false }
          .frame(maxWidth: 320)
      }
    }
  }

  private struct FilterBarDemo: View {
    var fields = [
      FilterField("Status", values: ["Open", "Closed", "In review"]),
      FilterField("Priority", values: ["High", "Medium", "Low"]),
      FilterField("Owner", values: ["Me", "Team", "Unassigned"]),
    ]
    @State var filters = [FilterCondition("Status", "is", "Open")]

    var body: some View {
      FilterBar(fields: fields, filters: $filters)
        .frame(maxWidth: 480)
    }
  }

  private struct FontPickerDemo: View {
    var families = ["Arial", "Georgia", "Menlo"]
    @State var choice = FontChoice(family: "Arial", size: 14)

    var body: some View {
      FontPicker(selection: $choice, families: families)
    }
  }

  private struct RatingDemo: View {
    var maximum = 5
    var half = true
    var readOnly = false
    @State var score = 3.5

    var body: some View {
      Rating("Score", value: $score, maximum: maximum, half: half, readOnly: readOnly)
    }
  }
#endif

struct MultilineEditorDemo: View {
  @State private var draft = "Line one\nLine two"
  @State private var status = "Ready"
  @State private var focusToken = 0

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      DazzUI.TextField(
        text: $draft,
        placeholder: "Type notes…",
        multiline: true,
        showCount: true,
        autoGrow: true,
        rows: 2,
        maxRows: 5,
        submitOnMetaReturn: true,
        focusToken: focusToken,
        onSubmit: { status = "Submitted \(draft.count) chars" },
        onEscape: { status = "Escaped" }
      )
      HStack(spacing: 8) {
        DazzUI.Button("Focus editor", size: .small, variant: .normal) {
          focusToken += 1
        }
        SwiftUI.Text(status)
          .foregroundStyle(.secondary)
      }
    }
    .frame(maxWidth: 360)
  }
}

struct BorderlessPasteEditorDemo: View {
  @State private var note = ""
  @State private var pasteNote = "Paste text or an image"
  @FocusState private var editorFocused: Bool

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      Card(variant: .outlined) {
        DazzUI.TextField(
          text: $note,
          placeholder: "Borderless editor with 26pt line height…",
          multiline: true,
          autoGrow: true,
          rows: 2,
          maxRows: 4,
          lineHeight: 26,
          borderless: true,
          submitOnReturn: true,
          focused: $editorFocused,
          onSubmit: { pasteNote = "Submitted" },
          onPaste: { clipboard in
            if clipboard.hasImage() {
              pasteNote = "Intercepted clipboard image"
              return true
            }
            pasteNote = "Allowed default text paste"
            return false
          }
        )
      }
      HStack(spacing: 8) {
        DazzUI.Button(editorFocused ? "Blur" : "Focus", size: .small, variant: .recessed) {
          editorFocused.toggle()
        }
        SwiftUI.Text(pasteNote)
          .foregroundStyle(.secondary)
      }
    }
    .frame(maxWidth: 360)
  }
}

struct SelectableTextDemo: View {
  var sample =
    "Read-only selectable text supports custom line height, keyboard focus, and programmatic Select All across desktop platforms."
  var mono = false
  var lineHeight: CGFloat? = 24
  @State private var selectAllTrigger = 0
  @State private var status = "Drag to select or click Select All"

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      Card(variant: .outlined) {
        SelectableText(
          sample,
          lineHeight: lineHeight,
          mono: mono,
          selectAllTrigger: selectAllTrigger,
          onSelectAll: { selected in
            status = "Selected \(selected.count) characters"
          }
        )
      }
      HStack(spacing: 8) {
        DazzUI.Button("Select All", size: .small, variant: .recessed) {
          selectAllTrigger += 1
        }
        SwiftUI.Text(status)
          .foregroundStyle(.secondary)
      }
    }
    .frame(maxWidth: 380)
  }
}

struct PlatformKeyCapDemo: View {
  private let shortcuts = ["CmdOrCtrl+C", "CmdOrCtrl+Shift+E", "Option+Enter", "Option+Space"]

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      ForEach(KeyCapPlatform.allCases, id: \.self) { platform in
        HStack(spacing: 8) {
          SwiftUI.Text(platform.rawValue)
            .frame(width: 72, alignment: .leading)
            .foregroundStyle(.secondary)
          ForEach(shortcuts, id: \.self) { shortcut in
            KeyCap(shortcut: shortcut, platform: platform, variant: .key)
          }
        }
      }
    }
  }
}

struct AccessibleSwitchDemo: View {
  @State private var enabled = true
  @State private var highContrastPreview = true
  @Environment(\.theme) private var theme

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack(spacing: 12) {
        DazzUI.Switch(
          checked: enabled,
          onCheckedChange: { next in
            withAccessibleAnimation(theme.vars.motion) {
              enabled = next
            }
          },
          accessibilityLabel: "Auto-sync",
          accessibilityOnValue: "Enabled",
          accessibilityOffValue: "Disabled"
        )
        SwiftUI.Text(enabled ? "Enabled" : "Disabled")
          .accessibleMotion(theme.vars.motion, value: enabled)
      }
      HStack(spacing: 12) {
        DazzUI.Button("High-contrast focus preview", size: .small, variant: .normal) {
          highContrastPreview.toggle()
        }
        .focusRing(
          visible: highContrastPreview,
          color: theme.vars.focusRing,
          cornerRadius: theme.vars.radiusMedium,
          width: theme.vars.focusWidth
        )
        .environment(
          \.accessibilityDisplayPreferences,
          AccessibilityDisplayPreferences(increaseContrast: highContrastPreview)
        )
      }
    }
  }
}
