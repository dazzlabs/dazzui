import SwiftUI

public struct Popconfirm<Trigger: View>: View {
  @Environment(\.theme) private var theme
  @State private var open = false
  private let title: String
  private let description: String?
  private let confirmLabel: String
  private let onConfirm: () -> Void
  private let trigger: (PopoverTriggerState) -> Trigger
  public init(
    _ title: String, description: String? = nil, confirmLabel: String = "Confirm",
    onConfirm: @escaping () -> Void,
    @ViewBuilder trigger: @escaping (PopoverTriggerState) -> Trigger
  ) {
    self.title = title
    self.description = description
    self.confirmLabel = confirmLabel
    self.onConfirm = onConfirm
    self.trigger = trigger
  }
  public var body: some View {
    let v = theme.vars
    trigger(.init(open: open, toggle: { open.toggle() }))
      .floatingPanel(isPresented: $open, align: .center, gap: v.spacing1, modal: false) {
        PopoverPanel(width: 268) {
          Text(title).font(v.labelLarge.font)
          if let description {
            Text(description).foregroundStyle(v.colorContentSecondary).padding(.top, v.spacing1)
          }
          HStack(spacing: v.spacing2) {
            Spacer()
            Button("Cancel") { open = false }
            Button(confirmLabel, variant: .filled, tint: .danger) {
              open = false
              onConfirm()
            }
          }.padding(.top, v.spacing3)
        }
      }
  }
}

public struct TeachingTip<Trigger: View>: View {
  @Environment(\.theme) private var theme
  @State private var open = false
  @State private var index = 0
  private let steps: [(title: String, description: String)]
  private let onSkip: () -> Void
  private let onFinish: () -> Void
  private let trigger: (PopoverTriggerState) -> Trigger
  public init(
    steps: [(title: String, description: String)], onSkip: @escaping () -> Void = {},
    onFinish: @escaping () -> Void = {},
    @ViewBuilder trigger: @escaping (PopoverTriggerState) -> Trigger
  ) {
    self.steps = steps
    self.onSkip = onSkip
    self.onFinish = onFinish
    self.trigger = trigger
  }
  public var body: some View {
    let v = theme.vars
    trigger(
      .init(
        open: open,
        toggle: {
          if !open { index = 0 }
          open.toggle()
        })
    )
    .floatingPanel(isPresented: $open, align: .center, gap: v.spacing1, modal: false) {
      if steps.indices.contains(index) {
        let last = index == steps.count - 1
        PopoverPanel(width: 272) {
          Text(steps[index].title).font(v.labelLarge.font)
          Text(steps[index].description).foregroundStyle(v.colorContentSecondary).padding(
            .top, v.spacing1)
          HStack(spacing: v.spacing2) {
            Text("\(index+1) / \(steps.count)")
            Spacer()
            Button("Skip", variant: .plain) {
              open = false
              onSkip()
            }
            Button(last ? "Done" : "Next", variant: .filled) {
              if last {
                open = false
                onFinish()
              } else {
                index += 1
              }
            }
          }.padding(.top, v.spacing3)
        }.overlay(alignment: .top) {
          Rectangle().fill(v.colorSurfaceOverlay).frame(width: v.spacing2, height: v.spacing2)
            .rotationEffect(.degrees(45)).offset(y: -v.spacing1)
        }.padding(.top, v.spacing2)
      }
    }
  }
}

public struct Wizard<Content: View>: View {
  @Environment(\.theme) private var theme
  @State private var index = 0
  @State private var error: String?
  private let steps: [String]
  private let validate: (Int) -> String?
  private let onFinish: () -> Void
  private let content: (Int) -> Content
  public init(
    steps: [String], validate: @escaping (Int) -> String? = { _ in nil },
    onFinish: @escaping () -> Void, @ViewBuilder content: @escaping (Int) -> Content
  ) {
    self.steps = steps
    self.validate = validate
    self.onFinish = onFinish
    self.content = content
  }
  public var body: some View {
    let v = theme.vars
    if steps.indices.contains(index) {
      let last = index == steps.count - 1
      VStack(alignment: .leading, spacing: v.spacing3) {
        StepList {
          ForEach(steps.indices, id: \.self) { i in
            Step(steps[i], status: i == index ? .active : i < index ? .done : .idle)
          }
        }
        content(index).id(index)
        if let error { Text(error).foregroundStyle(v.colorDanger[500]) }
        HStack(spacing: v.spacing2) {
          Spacer()
          Button("Back", enabled: index > 0) {
            error = nil
            index -= 1
          }
          Button(last ? "Finish" : "Next", variant: .filled) {
            error = validate(index)
            guard error == nil else { return }
            if last { onFinish() } else { index += 1 }
          }
        }
      }.font(v.bodySmall.font).foregroundStyle(v.colorContent).padding(v.spacing4).background(
        v.colorSurface
      )
      .border(v.colorBorder, width: v.strokeHairline, cornerRadius: v.radiusLarge)
    }
  }
}

public struct LoadingOverlay<Content: View>: View {
  @Environment(\.theme) private var theme
  private let busy: Bool
  private let label: String
  private let content: Content
  public init(busy: Bool, label: String = "Loading", @ViewBuilder content: () -> Content) {
    self.busy = busy
    self.label = label
    self.content = content()
  }
  public var body: some View {
    let v = theme.vars
    content.disabled(busy).allowsHitTesting(!busy).accessibilityHidden(busy).overlay {
      if busy {
        ZStack {
          v.colorSurface.opacity(0.65)
          HStack(spacing: v.spacing2) {
            Spinner(label: label)
            Text(label).font(v.bodySmall.font).foregroundStyle(v.colorContent).accessibilityHidden(
              true)
          }.padding(.vertical, v.spacing2).padding(.horizontal, v.spacing3).background(
            v.colorSurfaceOverlay, in: RoundedRectangle(cornerRadius: v.radiusLarge)
          ).border(v.colorBorder, width: v.strokeHairline, cornerRadius: v.radiusLarge)
        }
      }
    }
  }
}

public struct ShortcutGroup {
  public let title: String
  public let items: [(label: String, keys: [String])]
  public init(_ title: String, items: [(label: String, keys: [String])]) {
    self.title = title
    self.items = items
  }
}

/// Present this sheet from the window's Command-? action.
public struct ShortcutsDialog: View {
  @Environment(\.theme) private var theme
  @State private var query: String
  private let groups: [ShortcutGroup]
  private let onDismiss: () -> Void
  public init(groups: [ShortcutGroup], initialQuery: String = "", onDismiss: @escaping () -> Void) {
    self.groups = groups
    self.onDismiss = onDismiss
    _query = State(initialValue: initialQuery)
  }
  private var results: [ShortcutGroup] {
    let needle = query.trimmingCharacters(in: .whitespacesAndNewlines)
    return groups.compactMap { group in
      let items = group.items.filter { item in
        needle.isEmpty
          || ([group.title, item.label] + item.keys).joined(separator: " ")
            .localizedCaseInsensitiveContains(needle)
      }
      return items.isEmpty ? nil : ShortcutGroup(group.title, items: items)
    }
  }
  public var body: some View {
    let v = theme.vars
    let matches = results
    Dialog(width: 380, onDismiss: onDismiss) {
      DialogHeader("Keyboard shortcuts")
      DialogBody {
        VStack(alignment: .leading, spacing: v.spacing3) {
          TextField(text: $query, placeholder: "Search shortcuts").accessibilityLabel(
            "Search shortcuts")
          ViewThatFits(in: .vertical) {
            rows(matches)
            ScrollView { rows(matches) }.frame(height: 280)
          }.frame(maxHeight: 280, alignment: .top).fixedSize(horizontal: false, vertical: true)
        }
      }
      DialogFooter {
        Spacer()
        Button("Done", action: onDismiss)
      }
    }
  }
  private func rows(_ matches: [ShortcutGroup]) -> some View {
    let v = theme.vars
    return VStack(alignment: .leading, spacing: v.spacing4) {
      if matches.isEmpty { Text("No shortcuts found") }
      ForEach(matches.indices, id: \.self) { i in
        let group = matches[i]
        VStack(alignment: .leading, spacing: v.spacing2) {
          Text(group.title).bold()
          ForEach(group.items.indices, id: \.self) { j in
            let item = group.items[j]
            HStack(spacing: v.spacing2) {
              Text(item.label)
              Spacer()
              ForEach(item.keys.indices, id: \.self) { k in KeyCap(item.keys[k]) }
            }
          }
        }
      }
    }.font(v.bodySmall.font).foregroundStyle(v.colorContent)
  }
}
