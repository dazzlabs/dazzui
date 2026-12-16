#if os(macOS)
  import SwiftUI
  import FluentIcons

  public struct NotificationItem: Identifiable {
    public var id: String
    public var title: String
    public var timestamp: String
    public var severity: String
    public var tint: Tint
    public var unread: Bool
    public var progress: Double?
    public var onCancel: (() -> Void)?
    public var action: (label: String, perform: () -> Void)?
    public init(
      id: String, title: String, timestamp: String, severity: String, tint: Tint = .info,
      unread: Bool = true, progress: Double? = nil, onCancel: (() -> Void)? = nil,
      action: (label: String, perform: () -> Void)? = nil
    ) {
      self.id = id
      self.title = title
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
      let unread = items.filter(\.unread).count
      VStack(spacing: 0) {
        HStack(spacing: v.spacing2) {
          Text("Notifications").font(v.labelMedium.font)
          if unread > 0 {
            Badge(size: .small) { Text(String(unread)) }.accessibilityLabel("\(unread) unread")
          }
          Spacer(minLength: 0)
          if unread > 0 {
            Button(
              size: .small, variant: .plain, tint: .neutral,
              action: {
                for index in items.indices { items[index].unread = false }
              }
            ) { Text("Read all") }
          }
          Button(
            size: .small, variant: .plain, tint: .neutral, enabled: !items.isEmpty,
            action: { items = [] }
          ) { Text("Clear all") }
        }.padding(v.spacing2).background(v.colorSurfaceMuted)
        if items.isEmpty {
          Text("No notifications").foregroundStyle(v.colorContentSecondary).padding(v.spacing4)
        } else {
          ViewThatFits(in: .vertical) {
            rows.fixedSize(horizontal: false, vertical: true)
            ScrollView { rows }
          }.frame(maxHeight: v.toastMaxWidth, alignment: .top)
        }
      }.font(v.bodySmall.font)
        .foregroundStyle(v.colorContent)
        .background(v.colorSurfaceOverlay)
        .clipShape(RoundedRectangle(cornerRadius: v.controlContainerRadius))
        .border(v.colorBorder, width: v.strokeHairline, cornerRadius: v.controlContainerRadius)
    }
    private var rows: some View {
      let v = theme.vars
      return VStack(spacing: 0) {
        ForEach(items) { item in
          VStack(alignment: .leading, spacing: v.spacing15) {
            HStack(spacing: v.spacing2) {
              Badge(size: .small, tint: item.tint) { Text(item.severity) }
              Text(item.timestamp).font(v.captionSmall.font).foregroundStyle(
                v.colorContentSecondary)
              Spacer(minLength: 0)
              if item.unread {
                Circle().fill(v.ramp(.primary)[600]).frame(width: v.spacing15, height: v.spacing15)
                  .accessibilityLabel("Unread")
              }
              IconButton(label: "Clear " + item.title, icon: .dismiss12Regular, size: .small) {
                items.removeAll { $0.id == item.id }
              }
            }
            Text(item.title).fixedSize(horizontal: false, vertical: true)
              .frame(minHeight: v.bodySmall.lineHeight)
            if let value = item.progress {
              Progress(value: value, size: .small, tint: item.tint).accessibilityLabel(item.title)
            }
            if item.action != nil || item.onCancel != nil {
              HStack(spacing: v.spacing1) {
                if let action = item.action {
                  Button(size: .small, variant: .tinted, action: action.perform) {
                    Text(action.label)
                  }
                }
                if let cancel = item.onCancel {
                  Button(size: .small, variant: .plain, tint: .neutral, action: cancel) {
                    Text("Cancel")
                  }
                }
              }
            }
          }.padding(.horizontal, v.spacing3).padding(.vertical, v.spacing2)
            .overlay(alignment: .top) {
              Rectangle().fill(v.colorBorder).frame(height: v.strokeHairline)
            }
        }
      }
    }
  }
#endif
