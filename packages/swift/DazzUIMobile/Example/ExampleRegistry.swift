import SwiftUI
import DazzUIMobile

final class UnifiedGalleryStore: ObservableObject {
  let model = UnifiedGalleryModel()

  init() {
    model.onChange = { [weak self] in
      self?.objectWillChange.send()
    }
  }
}

struct UnifiedGalleryExampleView: View {
  @StateObject private var store = UnifiedGalleryStore()

  var body: some View {
    DazzMobileSwiftUIView(node: buildUnifiedGallery(store.model))
  }
}

struct MobileExampleEntry: Identifiable {
  let id: String
  let name: String
  let summary: String
  let category: String
  let icon: ExampleIcon
  let makeView: () -> AnyView

  init<V: View>(
    id: String,
    name: String,
    summary: String,
    category: String,
    icon: ExampleIcon,
    @ViewBuilder content: @escaping () -> V
  ) {
    self.id = id
    self.name = name
    self.summary = summary
    self.category = category
    self.icon = icon
    self.makeView = { AnyView(content()) }
  }
}

enum MobileExampleRegistry {
  static let categories: [String] = [
    "Actions",
    "Inputs",
    "Selection",
    "Navigation",
    "Presentation",
    "Display",
  ]

  static let all: [MobileExampleEntry] = [
    // Actions
    MobileExampleEntry(
      id: "buttons",
      name: "Buttons",
      summary: "Bordered, prominent, plain, roles, control sizes, and disabled states.",
      category: "Actions",
      icon: .handTap
    ) {
      ButtonExampleView()
    },
    MobileExampleEntry(
      id: "menus",
      name: "Menus",
      summary: "Pull-down menus, nested submenus, pickers, and primary actions.",
      category: "Actions",
      icon: .ellipsisCircle
    ) {
      MenuExampleView()
    },
    MobileExampleEntry(
      id: "context-menus",
      name: "Context Menus",
      summary: "Long-press contextual actions, destructive roles, and previews.",
      category: "Actions",
      icon: .contextMenu
    ) {
      ContextMenuExampleView()
    },
    MobileExampleEntry(
      id: "links-and-share",
      name: "Links & Share",
      summary: "External links, ShareLink items, and grouped action controls.",
      category: "Actions",
      icon: .share
    ) {
      LinkAndShareExampleView()
    },

    // Inputs
    MobileExampleEntry(
      id: "text-fields",
      name: "Text Fields",
      summary: "TextField, SecureField, TextEditor, validation states, and axis growth.",
      category: "Inputs",
      icon: .textCursor
    ) {
      TextFieldExampleView()
    },
    MobileExampleEntry(
      id: "search",
      name: "Search",
      summary: "Live .searchable filtering, suggestions, and empty search states.",
      category: "Inputs",
      icon: .search
    ) {
      SearchExampleView()
    },
    MobileExampleEntry(
      id: "sliders",
      name: "Sliders",
      summary: "Continuous and stepped sliders with min/max labels and live readouts.",
      category: "Inputs",
      icon: .sliders
    ) {
      SliderExampleView()
    },
    MobileExampleEntry(
      id: "steppers",
      name: "Steppers",
      summary: "Bounded and custom-step increment controls with disabled states.",
      category: "Inputs",
      icon: .plusMinus
    ) {
      StepperExampleView()
    },
    MobileExampleEntry(
      id: "date-pickers",
      name: "Date Pickers",
      summary: "Compact, graphical, and wheel date and time selection styles.",
      category: "Inputs",
      icon: .calendar
    ) {
      DatePickerExampleView()
    },
    MobileExampleEntry(
      id: "color-pickers",
      name: "Color Pickers",
      summary: "System colour picker with opacity support and live token preview.",
      category: "Inputs",
      icon: .eyedropper
    ) {
      ColorPickerExampleView()
    },

    // Selection
    MobileExampleEntry(
      id: "toggles",
      name: "Toggles",
      summary: "Switches, button-style toggles, tinted rows, and disabled controls.",
      category: "Selection",
      icon: .toggle
    ) {
      ToggleExampleView()
    },
    MobileExampleEntry(
      id: "pickers",
      name: "Pickers",
      summary: "Segmented, menu, inline, wheel, and navigation-link pickers.",
      category: "Selection",
      icon: .checklist
    ) {
      PickerExampleView()
    },
    MobileExampleEntry(
      id: "multi-selection",
      name: "Multi-Selection",
      summary: "Selecting multiple items with checkmark rows and bulk controls.",
      category: "Selection",
      icon: .checkCircle
    ) {
      MultiSelectionExampleView()
    },

    // Navigation
    MobileExampleEntry(
      id: "navigation",
      name: "Navigation",
      summary: "Hierarchical NavigationLink drills, detail destinations, and toolbars.",
      category: "Navigation",
      icon: .directions
    ) {
      NavigationExampleView()
    },
    MobileExampleEntry(
      id: "tab-view",
      name: "Tab View",
      summary: "Tabbed and paged containers with badges and active tinting.",
      category: "Navigation",
      icon: .tabs
    ) {
      TabViewExampleView()
    },
    MobileExampleEntry(
      id: "disclosure",
      name: "Disclosure",
      summary: "Expandable DisclosureGroup panels and nested outline sections.",
      category: "Navigation",
      icon: .chevronDownCircle
    ) {
      DisclosureExampleView()
    },

    // Presentation
    MobileExampleEntry(
      id: "sheets",
      name: "Sheets",
      summary: "Modal sheets with medium and large presentation detents.",
      category: "Presentation",
      icon: .sheetMedium
    ) {
      SheetExampleView()
    },
    MobileExampleEntry(
      id: "alerts",
      name: "Alerts",
      summary: "Standard, destructive, multi-button, and text-input alerts.",
      category: "Presentation",
      icon: .alertTriangle
    ) {
      AlertExampleView()
    },
    MobileExampleEntry(
      id: "confirmation-dialogs",
      name: "Confirmation Dialogs",
      summary: "Action sheets with destructive, default, and cancel actions.",
      category: "Presentation",
      icon: .questionCircle
    ) {
      ConfirmationDialogExampleView()
    },
    MobileExampleEntry(
      id: "popovers",
      name: "Popovers",
      summary: "Anchored popovers with interactive controls and live theme colours.",
      category: "Presentation",
      icon: .popover
    ) {
      PopoverExampleView()
    },

    // Display
    MobileExampleEntry(
      id: "lists-and-forms",
      name: "Lists & Forms",
      summary: "Grouped sections, swipe actions, badges, and labelled rows.",
      category: "Display",
      icon: .list
    ) {
      ListAndFormExampleView()
    },
    MobileExampleEntry(
      id: "progress-and-gauges",
      name: "Progress & Gauges",
      summary: "Linear, circular, indeterminate progress views and capacity gauges.",
      category: "Display",
      icon: .gauge
    ) {
      ProgressAndGaugeExampleView()
    },
    MobileExampleEntry(
      id: "typography",
      name: "Typography",
      summary: "Dynamic Type styles paired with the ds content ink hierarchy.",
      category: "Display",
      icon: .textFormat
    ) {
      TypographyExampleView()
    },
    MobileExampleEntry(
      id: "badges-and-status",
      name: "Badges & Status",
      summary: "Semantic MobileTone pills, banners, and status indicators.",
      category: "Display",
      icon: .tag
    ) {
      BadgeAndStatusExampleView()
    },
    MobileExampleEntry(
      id: "empty-states",
      name: "Empty States",
      summary: "Structured placeholder views with icons, guidance, and actions.",
      category: "Display",
      icon: .tray
    ) {
      EmptyStateExampleView()
    },
    MobileExampleEntry(
      id: "grids-and-cards",
      name: "Grids & Cards",
      summary: "Adaptive LazyVGrid and Grid layouts over ds surface tokens.",
      category: "Display",
      icon: .grid
    ) {
      GridAndCardExampleView()
    },
    MobileExampleEntry(
      id: "unified-gallery",
      name: "Unified Gallery",
      summary: "Single-codebase cross-platform DazzUIMobile gallery shared with Android and HarmonyOS.",
      category: "Display",
      icon: .palette
    ) {
      UnifiedGalleryExampleView()
    },
  ]

  static func examples(in category: String) -> [MobileExampleEntry] {
    all.filter { $0.category == category }
  }

  static func example(id: String) -> MobileExampleEntry? {
    all.first { $0.id == id }
  }
}
