import SwiftUI
import DazzUIMobile

// MARK: - SheetExampleView

struct SheetExampleView: View {
  @Environment(\.mobilePalette) private var palette
  @State private var showDetentSheet = false
  @State private var selectedDetent: SheetDetentOption = .medium
  @State private var showDragIndicator = true
  @State private var selectedItem: SheetPreviewItem?
  @State private var showGuardedSheet = false
  @State private var savedNote = "Initial note"

  private let sampleItems: [SheetPreviewItem] = [
    SheetPreviewItem(
      id: "accent",
      title: "Accent Summary",
      detail: "Item-driven sheet presenting primary accent styling.",
      icon: .sparkles,
      tone: .accent
    ),
    SheetPreviewItem(
      id: "info",
      title: "Diagnostics",
      detail: "Item-driven sheet presenting informational tone surfaces.",
      icon: .infoCircle,
      tone: .info
    ),
    SheetPreviewItem(
      id: "warning",
      title: "Storage Notice",
      detail: "Item-driven sheet presenting warning tone highlights.",
      icon: .alertTriangle,
      tone: .warning
    ),
  ]

  var body: some View {
    List {
      Section {
        Button {
          selectedDetent = .medium
          showDetentSheet = true
        } label: {
          ExampleLabel("Present Medium Sheet", icon: .sheetMedium)
        }
        .listRowBackground(palette.cell)

        Button {
          selectedDetent = .large
          showDetentSheet = true
        } label: {
          ExampleLabel("Present Large Sheet", icon: .sheetLarge)
        }
        .listRowBackground(palette.cell)

        Toggle("Show Drag Indicator", isOn: $showDragIndicator)
          .listRowBackground(palette.cell)
      } header: {
        Text("Presentation Detents")
      } footer: {
        Text("Drag the handle or tap the detent buttons inside the sheet to switch between .medium and .large.")
      }

      Section {
        ForEach(sampleItems) { item in
          Button {
            selectedItem = item
          } label: {
            HStack(spacing: 12) {
              ExampleIconView(item.icon, size: 16)
                .foregroundStyle(palette.ink(for: item.tone))
                .frame(width: 28, height: 28)
                .background(palette.surface(for: item.tone), in: RoundedRectangle(cornerRadius: 8))
              VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                  .font(.body.weight(.medium))
                  .foregroundStyle(palette.colorContent)
                Text(item.detail)
                  .font(.caption)
                  .foregroundStyle(palette.colorContentSecondary)
                  .lineLimit(1)
              }
              Spacer()
              ExampleIconView(.chevronsUpDown, size: 12)
                .foregroundStyle(palette.colorContentSubtle)
            }
          }
          .listRowBackground(palette.cell)
        }
      } header: {
        Text("Item-Driven Sheet")
      }

      Section {
        LabeledContent("Saved Note", value: savedNote)
          .listRowBackground(palette.cell)

        Button {
          showGuardedSheet = true
        } label: {
          ExampleLabel("Open Editor with Dismiss Guard", icon: .lockDocument)
        }
        .listRowBackground(palette.cell)
      } header: {
        Text("Interactive Dismiss Disabled")
      } footer: {
        Text("Editing text inside the sheet locks swipe-to-dismiss until you save or discard.")
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    #endif
    .mobileBackground()
    .sheet(isPresented: $showDetentSheet) {
      DetentSheetContent(
        selectedDetent: $selectedDetent,
        showDragIndicator: showDragIndicator
      )
      #if os(iOS) || os(macOS)
      .presentationDetents(
        [.medium, .large],
        selection: Binding(
          get: { selectedDetent.presentationDetent },
          set: { selectedDetent = $0 == .large ? .large : .medium }
        )
      )
      .presentationDragIndicator(showDragIndicator ? .visible : .hidden)
      #endif
    }
    .sheet(item: $selectedItem) { item in
      ItemDetailSheetContent(item: item)
        #if os(iOS) || os(macOS)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        #endif
    }
    .sheet(isPresented: $showGuardedSheet) {
      GuardedEditorSheet(savedNote: $savedNote)
        #if os(iOS) || os(macOS)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        #endif
    }
  }
}

private enum SheetDetentOption: Equatable {
  case medium
  case large

  #if os(iOS) || os(macOS)
  var presentationDetent: PresentationDetent {
    switch self {
    case .medium: return .medium
    case .large: return .large
    }
  }
  #endif
}

private struct SheetPreviewItem: Identifiable {
  let id: String
  let title: String
  let detail: String
  let icon: ExampleIcon
  let tone: MobileTone
}

private struct DetentSheetContent: View {
  @Environment(\.mobilePalette) private var palette
  @Environment(\.dismiss) private var dismiss
  @Binding var selectedDetent: SheetDetentOption
  let showDragIndicator: Bool

  var body: some View {
    NavigationStack {
      List {
        Section {
          HStack(spacing: 10) {
            Button("Medium") {
              selectedDetent = .medium
            }
            .buttonStyle(.borderedProminent)
            .disabled(selectedDetent == .medium)

            Button("Large") {
              selectedDetent = .large
            }
            .buttonStyle(.borderedProminent)
            .disabled(selectedDetent == .large)
          }
          .listRowBackground(palette.cell)

          LabeledContent("Drag Indicator", value: showDragIndicator ? "Visible" : "Hidden")
            .listRowBackground(palette.cell)
        } header: {
          Text("Active Detent")
        }

        Section {
          ForEach(MobileTone.allCases, id: \.self) { tone in
            HStack {
              Circle()
                .fill(palette.fill(for: tone))
                .frame(width: 10, height: 10)
              Text(tone.rawValue.capitalized)
                .foregroundStyle(palette.colorContent)
              Spacer()
              Text("Inherited")
                .font(.caption)
                .foregroundStyle(palette.ink(for: tone))
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(palette.surface(for: tone), in: Capsule())
            }
            .listRowBackground(palette.cell)
          }
        } header: {
          Text("Theme Inheritance")
        }
      }
      #if os(iOS)
      .listStyle(.insetGrouped)
      .navigationBarTitleDisplayMode(.inline)
      #endif
      .mobileBackground()
      .navigationTitle("Sheet Detents")
      .toolbar {
        ToolbarItem(placement: .confirmationAction) {
          Button("Done") { dismiss() }
        }
      }
    }
  }
}

private struct ItemDetailSheetContent: View {
  @Environment(\.mobilePalette) private var palette
  @Environment(\.dismiss) private var dismiss
  let item: SheetPreviewItem

  var body: some View {
    NavigationStack {
      VStack(spacing: 16) {
        ExampleIconView(item.icon, size: 32)
          .foregroundStyle(palette.onFill(for: item.tone))
          .frame(width: 64, height: 64)
          .background(palette.fill(for: item.tone), in: RoundedRectangle(cornerRadius: 16))

        Text(item.title)
          .font(.title3.weight(.semibold))
          .foregroundStyle(palette.colorContent)

        Text(item.detail)
          .font(.subheadline)
          .foregroundStyle(palette.colorContentSecondary)
          .multilineTextAlignment(.center)
          .padding(.horizontal, 24)

        Button("Dismiss Sheet") {
          dismiss()
        }
        .buttonStyle(.borderedProminent)
        .padding(.top, 8)
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .mobileBackground()
      .navigationTitle(item.title)
      #if os(iOS)
      .navigationBarTitleDisplayMode(.inline)
      #endif
      .toolbar {
        ToolbarItem(placement: .confirmationAction) {
          Button("Done") { dismiss() }
        }
      }
    }
  }
}

private struct GuardedEditorSheet: View {
  @Environment(\.mobilePalette) private var palette
  @Environment(\.dismiss) private var dismiss
  @Binding var savedNote: String
  @State private var draftNote = ""

  private var hasUnsavedChanges: Bool {
    draftNote != savedNote
  }

  var body: some View {
    NavigationStack {
      List {
        Section {
          TextField("Note", text: $draftNote)
            .listRowBackground(palette.cell)
        } header: {
          Text("Edit Note")
        } footer: {
          Text(
            hasUnsavedChanges
              ? "Unsaved changes detected — interactive swipe dismiss is locked."
              : "No changes yet — you can swipe down to dismiss."
          )
        }
      }
      #if os(iOS)
      .listStyle(.insetGrouped)
      .navigationBarTitleDisplayMode(.inline)
      #endif
      .mobileBackground()
      .navigationTitle("Dismiss Guard")
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Discard") { dismiss() }
        }
        ToolbarItem(placement: .confirmationAction) {
          Button("Save") {
            savedNote = draftNote
            dismiss()
          }
          .disabled(!hasUnsavedChanges)
        }
      }
    }
    #if os(iOS) || os(macOS)
    .interactiveDismissDisabled(hasUnsavedChanges)
    #endif
    .onAppear {
      draftNote = savedNote
    }
  }
}

// MARK: - AlertExampleView

struct AlertExampleView: View {
  @Environment(\.mobilePalette) private var palette
  @State private var showInfoAlert = false
  @State private var showConfirmAlert = false
  @State private var showDestructiveAlert = false
  @State private var showThreeButtonAlert = false
  @State private var showRenameAlert = false
  @State private var showSecureAlert = false

  @State private var itemName = "Primary Workspace"
  @State private var draftName = ""
  @State private var passcode = ""
  @State private var lastResult = "No alert triggered yet"
  @State private var lastTone: MobileTone = .neutral

  var body: some View {
    List {
      Section {
        HStack(spacing: 10) {
          Circle()
            .fill(palette.fill(for: lastTone))
            .frame(width: 10, height: 10)
          Text(lastResult)
            .font(.subheadline)
            .foregroundStyle(palette.colorContent)
        }
        .listRowBackground(palette.cell)
      } header: {
        Text("Last Result")
      }

      Section {
        Button("Informational Alert") {
          showInfoAlert = true
        }
        .listRowBackground(palette.cell)

        Button("Two-Button Confirmation") {
          showConfirmAlert = true
        }
        .listRowBackground(palette.cell)
      } header: {
        Text("Standard Alerts")
      }

      Section {
        Button("Destructive Action Alert", role: .destructive) {
          showDestructiveAlert = true
        }
        .listRowBackground(palette.cell)

        Button("Three-Button Choice Alert") {
          showThreeButtonAlert = true
        }
        .listRowBackground(palette.cell)
      } header: {
        Text("Destructive & Multi-Button")
      }

      Section {
        LabeledContent("Current Name", value: itemName)
          .listRowBackground(palette.cell)

        Button("Rename with TextField") {
          draftName = itemName
          showRenameAlert = true
        }
        .listRowBackground(palette.cell)

        Button("Verify with SecureField") {
          passcode = ""
          showSecureAlert = true
        }
        .listRowBackground(palette.cell)
      } header: {
        Text("Text Input Alerts")
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    #endif
    .mobileBackground()
    .alert("Synchronization Complete", isPresented: $showInfoAlert) {
      Button("OK", role: .cancel) {
        lastResult = "Acknowledged informational alert"
        lastTone = .info
      }
    } message: {
      Text("All tokens and component previews are up to date.")
    }
    .alert("Apply Theme Preset?", isPresented: $showConfirmAlert) {
      Button("Cancel", role: .cancel) {
        lastResult = "Cancelled confirmation alert"
        lastTone = .neutral
      }
      Button("Apply") {
        lastResult = "Confirmed action"
        lastTone = .success
      }
    } message: {
      Text("You can switch back at any time from the Themes tab.")
    }
    .alert("Delete Cached Data?", isPresented: $showDestructiveAlert) {
      Button("Delete", role: .destructive) {
        lastResult = "Triggered destructive delete"
        lastTone = .danger
      }
      Button("Cancel", role: .cancel) {
        lastResult = "Cancelled destructive alert"
        lastTone = .neutral
      }
    } message: {
      Text("This action removes temporary local previews and cannot be undone.")
    }
    .alert("Unsaved Draft", isPresented: $showThreeButtonAlert) {
      Button("Save Draft") {
        lastResult = "Selected Save Draft"
        lastTone = .success
      }
      Button("Discard Changes", role: .destructive) {
        lastResult = "Selected Discard Changes"
        lastTone = .danger
      }
      Button("Cancel", role: .cancel) {
        lastResult = "Dismissed three-button alert"
        lastTone = .neutral
      }
    } message: {
      Text("Choose whether to keep or discard edits before closing.")
    }
    .alert("Rename Item", isPresented: $showRenameAlert) {
      TextField("Item name", text: $draftName)
      Button("Cancel", role: .cancel) {
        lastResult = "Cancelled rename"
        lastTone = .neutral
      }
      Button("Save") {
        let trimmed = draftName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
          itemName = trimmed
          lastResult = "Renamed item to \"\(trimmed)\""
          lastTone = .accent
        }
      }
    } message: {
      Text("Enter a new label for this sample item.")
    }
    .alert("Confirm Passcode", isPresented: $showSecureAlert) {
      SecureField("4-digit code", text: $passcode)
      Button("Cancel", role: .cancel) {
        passcode = ""
        lastResult = "Cancelled passcode entry"
        lastTone = .neutral
      }
      Button("Verify") {
        let length = passcode.count
        passcode = ""
        lastResult = length > 0 ? "Submitted \(length)-character secure input" : "Submitted empty input"
        lastTone = length > 0 ? .success : .warning
      }
    } message: {
      Text("Demonstrates SecureField inside a native SwiftUI alert.")
    }
  }
}

// MARK: - ConfirmationDialogExampleView

struct ConfirmationDialogExampleView: View {
  @Environment(\.mobilePalette) private var palette
  @State private var showStandardDialog = false
  @State private var showDestructiveDialog = false
  @State private var showVisibilityDialog = false
  @State private var titleVisibilityChoice: DialogVisibilityChoice = .visible
  @State private var activeRow: DialogSampleRow?
  @State private var rows: [DialogSampleRow] = DialogSampleRow.defaults
  @State private var lastAction = "Choose a dialog below"
  @State private var lastTone: MobileTone = .neutral

  var body: some View {
    List {
      Section {
        HStack(spacing: 10) {
          Circle()
            .fill(palette.fill(for: lastTone))
            .frame(width: 10, height: 10)
          Text(lastAction)
            .font(.subheadline)
            .foregroundStyle(palette.colorContent)
        }
        .listRowBackground(palette.cell)
      } header: {
        Text("Last Selection")
      }

      Section {
        Button("Standard Action Options") {
          showStandardDialog = true
        }
        .confirmationDialog(
          "Item Actions",
          isPresented: $showStandardDialog,
          titleVisibility: .visible
        ) {
          Button("Duplicate") {
            lastAction = "Duplicated item"
            lastTone = .accent
          }
          Button("Move to Archive") {
            lastAction = "Moved item to archive"
            lastTone = .info
          }
          Button("Share Link") {
            lastAction = "Copied share link"
            lastTone = .success
          }
          Button("Cancel", role: .cancel) {
            lastAction = "Cancelled action dialog"
            lastTone = .neutral
          }
        } message: {
          Text("Select an operation to run on the current item.")
        }
        .listRowBackground(palette.cell)

        Button("Destructive Confirmation", role: .destructive) {
          showDestructiveDialog = true
        }
        .confirmationDialog(
          "Remove All Drafts?",
          isPresented: $showDestructiveDialog,
          titleVisibility: .visible
        ) {
          Button("Delete All Drafts", role: .destructive) {
            lastAction = "Deleted all drafts"
            lastTone = .danger
          }
          Button("Keep Drafts", role: .cancel) {
            lastAction = "Kept drafts"
            lastTone = .neutral
          }
        } message: {
          Text("Drafts deleted from this list cannot be recovered.")
        }
        .listRowBackground(palette.cell)
      } header: {
        Text("Action Sheets")
      }

      Section {
        Picker("Title Visibility", selection: $titleVisibilityChoice) {
          ForEach(DialogVisibilityChoice.allCases) { choice in
            Text(choice.label).tag(choice)
          }
        }
        .pickerStyle(.segmented)
        .listRowBackground(palette.cell)

        Button("Preview Title Visibility") {
          showVisibilityDialog = true
        }
        .confirmationDialog(
          "Export Format",
          isPresented: $showVisibilityDialog,
          titleVisibility: titleVisibilityChoice.visibility
        ) {
          Button("JSON") {
            lastAction = "Selected JSON (\(titleVisibilityChoice.label) title)"
            lastTone = .info
          }
          Button("CSV") {
            lastAction = "Selected CSV (\(titleVisibilityChoice.label) title)"
            lastTone = .info
          }
          Button("Cancel", role: .cancel) {}
        }
        .listRowBackground(palette.cell)
      } header: {
        Text("Title Visibility")
      }

      Section {
        ForEach(rows) { row in
          Button {
            activeRow = row
          } label: {
            HStack {
              ExampleLabel(row.title, icon: row.isPinned ? .pinFilled : .document)
                .foregroundStyle(palette.colorContent)
              Spacer()
              if row.isPinned {
                Text("Pinned")
                  .font(.caption.weight(.semibold))
                  .foregroundStyle(palette.accentText)
                  .padding(.horizontal, 8)
                  .padding(.vertical, 3)
                  .background(palette.accentSurface, in: Capsule())
              }
              ExampleIconView(.ellipsisCircle, size: 18)
                .foregroundStyle(palette.colorContentSubtle)
            }
          }
          .listRowBackground(palette.cell)
        }

        if rows.count < DialogSampleRow.defaults.count {
          Button("Restore Sample Rows") {
            withAnimation {
              rows = DialogSampleRow.defaults
            }
            lastAction = "Restored sample rows"
            lastTone = .success
          }
          .listRowBackground(palette.cell)
        }
      } header: {
        Text("Presenting Data Context")
      } footer: {
        Text("Tap any row to open a confirmationDialog bound to that item.")
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    #endif
    .mobileBackground()
    .confirmationDialog(
      activeRow?.title ?? "Row Actions",
      isPresented: Binding(
        get: { activeRow != nil },
        set: { if !$0 { activeRow = nil } }
      ),
      titleVisibility: .visible,
      presenting: activeRow
    ) { row in
      Button(row.isPinned ? "Unpin" : "Pin to Top") {
        if let index = rows.firstIndex(where: { $0.id == row.id }) {
          rows[index].isPinned.toggle()
          lastAction = rows[index].isPinned ? "Pinned \(row.title)" : "Unpinned \(row.title)"
          lastTone = .accent
        }
        activeRow = nil
      }
      Button("Remove \(row.title)", role: .destructive) {
        withAnimation {
          rows.removeAll { $0.id == row.id }
        }
        lastAction = "Removed \(row.title)"
        lastTone = .danger
        activeRow = nil
      }
      Button("Cancel", role: .cancel) {
        activeRow = nil
      }
    } message: { row in
      Text("Choose an action for \(row.title).")
    }
  }
}

private enum DialogVisibilityChoice: String, CaseIterable, Identifiable {
  case automatic
  case visible
  case hidden

  var id: String { rawValue }

  var label: String {
    switch self {
    case .automatic: return "Automatic"
    case .visible: return "Visible"
    case .hidden: return "Hidden"
    }
  }

  var visibility: Visibility {
    switch self {
    case .automatic: return .automatic
    case .visible: return .visible
    case .hidden: return .hidden
    }
  }
}

private struct DialogSampleRow: Identifiable {
  let id: String
  var title: String
  var isPinned: Bool

  static let defaults: [DialogSampleRow] = [
    DialogSampleRow(id: "alpha", title: "Release Checklist", isPinned: true),
    DialogSampleRow(id: "beta", title: "Token Audit", isPinned: false),
    DialogSampleRow(id: "gamma", title: "Icon Inventory", isPinned: false),
  ]
}

// MARK: - PopoverExampleView

struct PopoverExampleView: View {
  @Environment(\.mobilePalette) private var palette
  @State private var showInfoPopover = false
  @State private var showControlsPopover = false
  @State private var showEdgePopover = false
  @State private var popoverArrowEdge: PopoverEdgeChoice = .top
  @State private var liveToggle = true
  @State private var liveStrength: Double = 0.65
  @State private var inspectedTone: MobileTone?

  var body: some View {
    List {
      Section {
        Button {
          showInfoPopover = true
        } label: {
          ExampleLabel("Show Info Popover", icon: .infoCircle)
        }
        .popover(isPresented: $showInfoPopover) {
          VStack(alignment: .leading, spacing: 8) {
            ExampleLabel("Popover Info", icon: .sparkles)
              .font(.headline)
              .foregroundStyle(palette.colorContent)
            Text("Popovers anchor near their trigger and adapt cleanly on compact and regular widths.")
              .font(.subheadline)
              .foregroundStyle(palette.colorContentSecondary)
              .fixedSize(horizontal: false, vertical: true)
          }
          .padding(16)
          .frame(width: 260, alignment: .leading)
          .background(palette.colorSurface)
          .modifier(CompactPopoverModifier())
        }
        .listRowBackground(palette.cell)

        HStack {
          Button {
            showControlsPopover = true
          } label: {
            ExampleLabel("Quick Controls Popover", icon: .sliders)
          }
          .popover(isPresented: $showControlsPopover) {
            VStack(alignment: .leading, spacing: 14) {
              Text("Quick Controls")
                .font(.headline)
                .foregroundStyle(palette.colorContent)

              Toggle("Live Updates", isOn: $liveToggle)

              VStack(alignment: .leading, spacing: 4) {
                HStack {
                  Text("Intensity")
                    .font(.caption)
                    .foregroundStyle(palette.colorContentSecondary)
                  Spacer()
                  Text("\(Int(liveStrength * 100))%")
                    .font(.caption.weight(.semibold))
                    .monospacedDigit()
                    .foregroundStyle(palette.accentText)
                }
                Slider(value: $liveStrength, in: 0...1)
              }
            }
            .padding(16)
            .frame(width: 260)
            .background(palette.colorSurface)
            .modifier(CompactPopoverModifier())
          }

          Spacer()

          Text(liveToggle ? "\(Int(liveStrength * 100))%" : "Off")
            .font(.caption.weight(.semibold))
            .monospacedDigit()
            .foregroundStyle(palette.accentText)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(palette.accentSurface, in: Capsule())
        }
        .listRowBackground(palette.cell)
      } header: {
        Text("Anchored Popovers")
      }

      Section {
        Picker("Arrow Edge", selection: $popoverArrowEdge) {
          ForEach(PopoverEdgeChoice.allCases) { choice in
            Text(choice.label).tag(choice)
          }
        }
        .pickerStyle(.segmented)
        .listRowBackground(palette.cell)

        HStack {
          Spacer()
          Button {
            showEdgePopover = true
          } label: {
            ExampleLabel("Open (\(popoverArrowEdge.label))", icon: .move)
          }
          .buttonStyle(.borderedProminent)
          .popover(isPresented: $showEdgePopover, arrowEdge: popoverArrowEdge.edge) {
            VStack(alignment: .leading, spacing: 6) {
              Text("Arrow Edge: \(popoverArrowEdge.label)")
                .font(.headline)
                .foregroundStyle(palette.colorContent)
              Text("Preferred arrow direction when space permits.")
                .font(.caption)
                .foregroundStyle(palette.colorContentSecondary)
            }
            .padding(14)
            .frame(width: 230, alignment: .leading)
            .background(palette.colorSurface)
            .modifier(CompactPopoverModifier())
          }
          Spacer()
        }
        .padding(.vertical, 8)
        .listRowBackground(palette.cell)
      } header: {
        Text("Preferred Arrow Edge")
      }

      Section {
        LazyVGrid(
          columns: [GridItem(.adaptive(minimum: 92), spacing: 8)],
          spacing: 8
        ) {
          ForEach(MobileTone.allCases, id: \.self) { tone in
            Button {
              inspectedTone = tone
            } label: {
              Text(tone.rawValue.capitalized)
                .font(.caption.weight(.semibold))
                .foregroundStyle(palette.ink(for: tone))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(palette.surface(for: tone), in: RoundedRectangle(cornerRadius: 8))
                .overlay(
                  RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(palette.hairline(for: tone), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            .popover(
              isPresented: Binding(
                get: { inspectedTone == tone },
                set: { if !$0 && inspectedTone == tone { inspectedTone = nil } }
              )
            ) {
              VStack(alignment: .leading, spacing: 10) {
                Text("\(tone.rawValue.capitalized) Tone")
                  .font(.headline)
                  .foregroundStyle(palette.colorContent)

                HStack(spacing: 8) {
                  RoundedRectangle(cornerRadius: 6)
                    .fill(palette.fill(for: tone))
                    .frame(width: 28, height: 28)
                  RoundedRectangle(cornerRadius: 6)
                    .fill(palette.surface(for: tone))
                    .overlay(
                      RoundedRectangle(cornerRadius: 6)
                        .strokeBorder(palette.hairline(for: tone), lineWidth: 1)
                    )
                    .frame(width: 28, height: 28)
                  Text("Ink Sample")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(palette.ink(for: tone))
                }
              }
              .padding(14)
              .frame(width: 220, alignment: .leading)
              .background(palette.colorSurface)
              .modifier(CompactPopoverModifier())
            }
          }
        }
        .padding(.vertical, 4)
        .listRowBackground(palette.cell)
      } header: {
        Text("Tone Inspector Popovers")
      } footer: {
        Text("Tap any semantic tone pill to inspect its fill, surface wash, hairline, and ink.")
      }
    }
    #if os(iOS)
    .listStyle(.insetGrouped)
    #endif
    .mobileBackground()
  }
}

private enum PopoverEdgeChoice: String, CaseIterable, Identifiable {
  case top
  case bottom
  case leading
  case trailing

  var id: String { rawValue }

  var label: String { rawValue.capitalized }

  var edge: Edge {
    switch self {
    case .top: return .top
    case .bottom: return .bottom
    case .leading: return .leading
    case .trailing: return .trailing
    }
  }
}

private struct CompactPopoverModifier: ViewModifier {
  func body(content: Content) -> some View {
    #if os(iOS) || os(macOS)
    if #available(iOS 16.4, macOS 13.3, *) {
      content.presentationCompactAdaptation(.popover)
    } else {
      content
    }
    #else
    content
    #endif
  }
}
