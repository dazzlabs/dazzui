#if os(macOS)
  import SwiftUI
  import FluentIcons

  public struct NotificationItem: Identifiable {
    public var id: String
    public var title: String
    public var detail: String?
    public var timestamp: String
    public var severity: String
    public var tint: Tint
    public var unread: Bool
    public var progress: Double?
    public var onCancel: (() -> Void)?
    public var action: (label: String, perform: () -> Void)?
    public init(
      id: String, title: String, timestamp: String, severity: String, tint: Tint = .info,
      detail: String? = nil,
      unread: Bool = true, progress: Double? = nil, onCancel: (() -> Void)? = nil,
      action: (label: String, perform: () -> Void)? = nil
    ) {
      self.id = id
      self.title = title
      self.detail = detail
      self.timestamp = timestamp
      self.severity = severity
      self.tint = tint
      self.unread = unread
      self.progress = progress
      self.onCancel = onCancel
      self.action = action
    }
  }

  /// A history owned by the caller, so closing a popover keeps its tasks alive.
  /// Named NotificationPanel to leave Foundation.NotificationCenter unambiguous.
  public struct NotificationPanel: View {
    @Binding private var items: [NotificationItem]
    @Environment(\.theme) private var theme
    public init(items: Binding<[NotificationItem]>) { _items = items }
    public var body: some View {
      let v = theme.vars
      let tasks = items.filter { $0.progress != nil }
      let history = items.filter { $0.progress == nil }
      let unread = history.filter(\.unread).count
      VStack(spacing: 0) {
        HStack(spacing: v.spacing15) {
          Text("Notifications").font(v.labelMedium.font)
          if unread > 0 {
            Badge(size: .small) { Text(String(unread)) }.accessibilityLabel("\(unread) unread")
          }
          Spacer(minLength: 0)
          IconButton(
            label: "Read all", icon: .checkmark16Regular, size: .small, enabled: unread > 0
          ) {
            for index in items.indices where items[index].progress == nil {
              items[index].unread = false
            }
          }
          IconButton(
            label: "Clear history", icon: .broom16Regular, size: .small, enabled: !history.isEmpty
          ) {
            items.removeAll { $0.progress == nil }
          }
        }
        .padding(.leading, v.spacing35).padding(.trailing, v.spacing25).padding(
          .vertical, v.spacing2)
        Rectangle().fill(v.colorBorder).frame(height: v.strokeHairline)
        if !tasks.isEmpty {
          group(tasks, limit: 7 * v.controlSmallSize).background(v.colorSurfaceMuted)
        }
        if !history.isEmpty {
          if !tasks.isEmpty {
            Rectangle().fill(v.colorBorder).frame(height: v.strokeHairline)
            Text("Earlier").font(v.captionSmall.font).fontWeight(v.labelMedium.weight)
              .foregroundStyle(v.colorContentSubtle).frame(maxWidth: .infinity, alignment: .leading)
              .padding(.horizontal, v.spacing35).padding(.top, v.spacing3)
          }
          group(history, limit: 12 * v.controlSmallSize)
        }
        if items.isEmpty {
          Text("No notifications").font(v.bodySmall.font).foregroundStyle(v.colorContentSecondary)
            .padding(v.spacing4)
        }
      }
      .font(v.bodyMedium.font).foregroundStyle(v.colorContent)
      .background(v.colorSurfaceOverlay)
      .clipShape(RoundedRectangle(cornerRadius: v.radiusLarge))
      .border(v.colorBorder, width: v.strokeHairline, cornerRadius: v.radiusLarge)
    }

    private func group(_ entries: [NotificationItem], limit: CGFloat) -> some View {
      let v = theme.vars
      let rows = VStack(spacing: 0) {
        ForEach(entries) { item in
          if item.id != entries.first?.id {
            Rectangle().fill(v.colorBorder).frame(height: v.strokeHairline)
              .padding(.leading, v.spacing35 + v.iconMedium + v.spacing25).padding(
                .trailing, v.spacing35)
          }
          NotificationRow(item: item) {
            items.removeAll { $0.id == item.id && $0.progress == nil }
          }
        }
      }
      return ViewThatFits(in: .vertical) {
        rows.fixedSize(horizontal: false, vertical: true)
        ScrollArea { rows }
      }.frame(maxHeight: limit, alignment: .top).fixedSize(horizontal: false, vertical: true)
    }
  }

  private struct NotificationRow: View {
    @Environment(\.theme) private var theme
    @State private var hovered = false
    @FocusState private var focused: Bool
    let item: NotificationItem
    let clear: () -> Void

    private var glyph: FluentIcon {
      if item.progress != nil { return .arrowSync16Regular }
      switch item.tint {
      case .danger: return .errorCircle16Filled
      case .warning: return .warning16Filled
      case .success: return .checkmarkCircle16Filled
      case .neutral: return .subtractCircle16Regular
      default: return .info16Filled
      }
    }

    var body: some View {
      let v = theme.vars
      let active = item.progress != nil
      let unread = !active && item.unread
      let showClear = hovered || focused
      HStack(alignment: .top, spacing: v.spacing25) {
        Icon(glyph, size: v.iconMedium).foregroundStyle(v.ramp(active ? .primary : item.tint)[600])
          .frame(height: v.controlSmallSize)
        VStack(alignment: .leading, spacing: 0) {
          HStack(spacing: v.spacing15) {
            Text(item.title).fontWeight(unread ? v.labelMedium.weight : v.bodyMedium.weight)
              .fixedSize(horizontal: false, vertical: true).accessibilityLabel(
                item.severity + ", " + item.title)
            if unread {
              Circle().fill(v.colorPrimary[600]).frame(width: v.spacing15, height: v.spacing15)
                .accessibilityLabel("Unread")
            }
            Spacer(minLength: 0)
            if active {
              if let cancel = item.onCancel {
                Button("Cancel", size: .small, variant: .plain, tint: .neutral, action: cancel)
                  .padding(.trailing, -v.spacing2)
              }
            } else {
              ZStack(alignment: .trailing) {
                Text(item.timestamp).font(v.captionSmall.font).monospacedDigit().foregroundStyle(
                  v.colorContentSubtle
                ).opacity(showClear ? 0 : 1)
                IconButton(
                  label: "Clear " + item.title, icon: .dismiss12Regular, size: .small, action: clear
                )
                .focused($focused).opacity(showClear ? 1 : 0)
              }.fixedSize()
            }
          }.frame(minHeight: v.controlSmallSize)
          if let detail = item.detail {
            Text(detail).font(v.bodySmall.font).foregroundStyle(v.colorContentSecondary)
              .fixedSize(horizontal: false, vertical: true)
          }
          if let value = item.progress {
            let percent = min(100, max(0, value))
            HStack(spacing: v.spacing25) {
              Progress(value: percent, size: .small, tint: .primary).accessibilityLabel(item.title)
              Text("\(Int(percent.rounded()))%").font(v.captionSmall.font).monospacedDigit()
                .foregroundStyle(v.colorContentSecondary).fixedSize().accessibilityHidden(true)
            }.padding(.top, v.spacing1)
          }
          if let action = item.action {
            Button(
              action.label, size: .small, variant: .recessed, tint: .neutral, action: action.perform
            ).padding(.top, v.spacing2)
          }
        }
      }.padding(.vertical, v.spacing25).padding(.horizontal, v.spacing35)
        .contentShape(Rectangle()).onHover { hovered = $0 }
        .accessibilityElement(children: .contain)
        .accessibilityActions {
          if !active {
            SwiftUI.Button("Clear " + item.title, action: clear)
          }
        }
    }
  }
#endif
