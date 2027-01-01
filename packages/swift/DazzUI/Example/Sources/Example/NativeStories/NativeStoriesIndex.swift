import DazzUI
import SwiftUI

/// Native SwiftUI gallery stories for components outside the portable codegen
/// subset, plus native story extensions merged into compiled component pages.
enum NativeStories {
  static let all: [GalleryStory] = {
    var stories: [GalleryStory] = [
      activityBar,
      aside,
      banner,
      breadcrumb,
      colorPicker,
      commandPalette,
      copyButton,
      datePicker,
      desktopControls,
      dockArea,
      editableText,
      extras,
      guidance,
      inputGroup,
      inspector,
      passwordField,
      scrollArea,
      selectableText,
      splitButton,
      statusBar,
      statusDot,
      tabs,
      tokenField,
      toolbar,
      windowFrame,
    ]
    #if os(macOS) || os(Windows) || os(Linux)
      stories += [
        dataGrid,
        descriptionList,
        fileDropzone,
        filterBar,
        findReplaceBar,
        fontPicker,
        listView,
        notificationCenter,
        pagination,
        rating,
        treeDataGrid,
        typography,
      ]
    #endif
    return stories
  }()

  static let extensions: [GalleryStoryExtension] = [
    GalleryStoryExtension(
      id: "card",
      examples: [
        GalleryExample(title: "With CardHeader") {
          Card(variant: .outlined) {
            HStack {
              VStack(alignment: .leading) {
                SwiftUI.Text("Release pipeline").fontWeight(.semibold)
                SwiftUI.Text("Triggered on main branch tags.").foregroundStyle(.secondary)
              }
              Spacer()
              DazzUI.Button("Configure", size: .small, variant: .recessed) {}
            }
          } content: {
            SwiftUI.Text("Last deployment finished 14 minutes ago across 3 regions.")
              .foregroundStyle(.secondary)
          }
          .frame(maxWidth: 352)
        },
        GalleryExample(title: "Interactive and flush") {
          Card(variant: .outlined, padding: .none, interactive: true) {
            HStack {
              SwiftUI.Text("Production cluster").fontWeight(.semibold)
              Spacer()
              Badge(tint: .success) { SwiftUI.Text("Healthy") }
            }
            .padding(12)
          }
          .frame(maxWidth: 288)
        },
      ]
    ),
    GalleryStoryExtension(
      id: "checkbox",
      examples: [
        GalleryExample(
          title: "Group with parent toggle",
          note: "CheckboxGroup pairs a parent checkbox with indented children and tracks mixed state."
        ) {
          CheckboxGroupDemo()
        }
      ]
    ),
    GalleryStoryExtension(
      id: "tooltip",
      examples: [
        GalleryExample(
          title: "Shared group delay",
          note: "TooltipProvider shares the opening delay across sibling controls."
        ) {
          TooltipProvider {
            HStack(spacing: 8) {
              Tooltip("Edit") {
                IconButton(label: "Edit", icon: ExampleIcon.edit.glyph, action: {})
              }
              Tooltip("Copy") {
                IconButton(label: "Copy", icon: ExampleIcon.copy.glyph, action: {})
              }
              Tooltip("Delete") {
                IconButton(label: "Delete", icon: ExampleIcon.delete.glyph, action: {})
              }
              Tooltip("Settings") {
                IconButton(label: "Settings", icon: ExampleIcon.settings.glyph, action: {})
              }
            }
          }
        }
      ]
    ),
    GalleryStoryExtension(
      id: "text-field",
      examples: [
        GalleryExample(
          title: "Auto-grow with maxRows and command submit",
          note: "Grows from 2 to 5 rows before scrolling internally. Press Cmd/Ctrl+Return to submit, Escape to clear, or Tab to escape focus (Option/Alt+Tab inserts a tab)."
        ) {
          MultilineEditorDemo()
        },
        GalleryExample(
          title: "Custom line height, borderless, focus & paste hook",
          note: "Focuses via focusToken or external @FocusState, centers lines within custom lineHeight, and intercepts paste via NativeAPI.Clipboard."
        ) {
          BorderlessPasteEditorDemo()
        },
      ]
    ),
    GalleryStoryExtension(
      id: "dialog",
      examples: [
        GalleryExample(
          title: "Declarative dialogSheet and dialogHost",
          note: "Presents a centered modal dialog through .dialogSheet(item:) and .dialogHost() with ModalFocusRestorer, reduceTransparency-aware DialogScrim, and Escape dismissal."
        ) {
          DeclarativeDialogHostDemo()
        }
      ]
    ),
    GalleryStoryExtension(
      id: "sidebar",
      examples: [
        GalleryExample(
          title: "Unified header slot",
          note: "Aligns the pinned sidebar header strip with WindowToolbar while preserving uninterrupted macOS traffic-light clearance in collapsed icon mode."
        ) {
          UnifiedSidebarHeaderDemo()
        }
      ]
    ),
    GalleryStoryExtension(
      id: "toast",
      examples: [
        GalleryExample(
          title: "Multiline wrapping",
          note: "Long warning and danger messages wrap cleanly within maxWidth while short notices hug their natural width."
        ) {
          MultilineToastDemo()
        },
        GalleryExample(
          title: "WindowToastHost (non-activating floating overlay)",
          note: "Presents toasts in a floating NativeAPI.NativeOverlay with Escape dismissal, AccessibilityAnnouncement, and ToasterViewport fallback."
        ) {
          WindowToastHostDemo()
        },
      ]
    ),
    GalleryStoryExtension(
      id: "key-cap",
      examples: [
        GalleryExample(
          title: "Platform-formatted shortcuts",
          note: "Formats modifier chords using NativeAPI.DeviceInfo (macOS ⌘/⌥ glyphs vs Windows/Linux Ctrl/Alt labels)."
        ) {
          PlatformKeyCapDemo()
        }
      ]
    ),
    GalleryStoryExtension(
      id: "switch",
      examples: [
        GalleryExample(
          title: "Accessibility semantics, motion, and high-contrast focus",
          note: "Switch exposes built-in toggle traits and localized on/off values alongside withAccessibleAnimation, .accessibleMotion, and high-contrast focusRing width."
        ) {
          AccessibleSwitchDemo()
        }
      ]
    ),
  ]
}

private struct CheckboxGroupDemo: View {
  @State private var channels: Set<String> = ["email", "desktop"]
  private let all = ["email", "desktop", "mobile"]

  var body: some View {
    let allChecked = channels.count == all.count
    let mixed = !channels.isEmpty && !allChecked
    CheckboxGroup {
      Checkbox(
        checked: allChecked,
        indeterminate: mixed,
        onCheckedChange: { next in
          channels = next ? Set(all) : []
        }
      ) {
        SwiftUI.Text("All channels")
      }
    } content: {
      Checkbox(
        checked: channels.contains("email"),
        onCheckedChange: { toggle("email", $0) }
      ) {
        SwiftUI.Text("Email digest")
      }
      Checkbox(
        checked: channels.contains("desktop"),
        onCheckedChange: { toggle("desktop", $0) }
      ) {
        SwiftUI.Text("Desktop alerts")
      }
      Checkbox(
        checked: channels.contains("mobile"),
        onCheckedChange: { toggle("mobile", $0) }
      ) {
        SwiftUI.Text("Mobile push")
      }
    }
  }

  private func toggle(_ key: String, _ checked: Bool) {
    if checked {
      channels.insert(key)
    } else {
      channels.remove(key)
    }
  }
}
