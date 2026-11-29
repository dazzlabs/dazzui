import SwiftUI

/// Descriptor for a tab inside ``MobileFloatingTabBar``.
public struct MobileTabItem<ID: Hashable & Sendable>: Identifiable, Hashable, Sendable {
  public let id: ID
  public let title: String
  public let systemImage: String
  public let badgeCount: Int
  public let badgeTone: MobileTone

  public init(
    id: ID,
    title: String,
    systemImage: String,
    badgeCount: Int = 0,
    badgeTone: MobileTone = .warning
  ) {
    self.id = id
    self.title = title
    self.systemImage = systemImage
    self.badgeCount = badgeCount
    self.badgeTone = badgeTone
  }
}

/// Floating Liquid Glass-style capsule tab bar with an active selection lens
/// and optional detached trailing primary action orb.
public struct MobileFloatingTabBar<ID: Hashable & Sendable>: View {
  @Environment(\.mobilePalette) private var palette

  public let items: [MobileTabItem<ID>]
  @Binding public var selection: ID
  public let floatingAction: FloatingAction?

  public struct FloatingAction {
    public let systemImage: String
    public let accessibilityLabel: String
    public let isDisabled: Bool
    public let action: () -> Void

    public init(
      systemImage: String = "plus",
      accessibilityLabel: String,
      isDisabled: Bool = false,
      action: @escaping () -> Void
    ) {
      self.systemImage = systemImage
      self.accessibilityLabel = accessibilityLabel
      self.isDisabled = isDisabled
      self.action = action
    }
  }

  public init(
    items: [MobileTabItem<ID>],
    selection: Binding<ID>,
    floatingAction: FloatingAction? = nil
  ) {
    self.items = items
    self._selection = selection
    self.floatingAction = floatingAction
  }

  public var body: some View {
    HStack(spacing: 10) {
      HStack(spacing: 2) {
        ForEach(items) { item in
          tabButton(for: item)
        }
      }
      .padding(4)
      .frame(height: 54)
      .background(
        palette.floatingChrome.opacity(palette.isDark ? 0.90 : 0.94),
        in: Capsule()
      )
      .overlay(
        Capsule()
          .strokeBorder(palette.hairlineStrong, lineWidth: 1)
      )
      .shadow(
        color: Color.black.opacity(palette.isDark ? 0.42 : 0.14),
        radius: 16,
        x: 0,
        y: 8
      )

      if let floatingAction {
        MobileFloatingActionButton(
          systemImage: floatingAction.systemImage,
          accessibilityLabel: floatingAction.accessibilityLabel,
          isDisabled: floatingAction.isDisabled,
          action: floatingAction.action
        )
      }
    }
    .padding(.horizontal, 16)
    .padding(.top, 6)
    .padding(.bottom, 8)
  }

  private func tabButton(for item: MobileTabItem<ID>) -> some View {
    let isSelected = selection == item.id
    return Button {
      withAnimation(.easeInOut(duration: 0.18)) {
        selection = item.id
      }
    } label: {
      VStack(spacing: 2) {
        ZStack(alignment: .topTrailing) {
          Image(systemName: item.systemImage)
            .font(.system(size: 16, weight: isSelected ? .semibold : .medium))
            .frame(width: 26, height: 20)

          if item.badgeCount > 0 {
            Text(item.badgeCount > 99 ? "99+" : "\(item.badgeCount)")
              .font(.system(size: 9.5, weight: .bold).monospaced())
              .foregroundStyle(palette.onFill(for: item.badgeTone))
              .padding(.horizontal, 4.5)
              .padding(.vertical, 1)
              .background(palette.fill(for: item.badgeTone), in: Capsule())
              .offset(x: 11, y: -4)
          }
        }

        Text(item.title)
          .font(.system(size: 10.5, weight: isSelected ? .semibold : .medium))
          .lineLimit(1)
      }
      .foregroundStyle(isSelected ? palette.accentText : palette.colorContentMuted)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(
        isSelected ? palette.accentSurface : Color.clear,
        in: Capsule()
      )
      .contentShape(Capsule())
    }
    .buttonStyle(.plain)
  }
}

/// Detached circular floating action button sized to pair with ``MobileFloatingTabBar``.
public struct MobileFloatingActionButton: View {
  @Environment(\.mobilePalette) private var palette

  public let systemImage: String
  public let accessibilityLabel: String
  public let isDisabled: Bool
  public let size: CGFloat
  public let action: () -> Void

  public init(
    systemImage: String = "plus",
    accessibilityLabel: String,
    isDisabled: Bool = false,
    size: CGFloat = 54,
    action: @escaping () -> Void
  ) {
    self.systemImage = systemImage
    self.accessibilityLabel = accessibilityLabel
    self.isDisabled = isDisabled
    self.size = size
    self.action = action
  }

  public var body: some View {
    Button(action: action) {
      Image(systemName: systemImage)
        .font(.system(size: 20, weight: .semibold))
        .foregroundStyle(palette.onAccent)
        .frame(width: size, height: size)
        .background(palette.accent, in: Circle())
        .shadow(
          color: Color.black.opacity(palette.isDark ? 0.44 : 0.18),
          radius: 14,
          x: 0,
          y: 6
        )
        .opacity(isDisabled ? 0.42 : 1.0)
    }
    .buttonStyle(.plain)
    .disabled(isDisabled)
    .accessibilityLabel(accessibilityLabel)
  }
}

/// Circular chrome icon button for mobile navigation headers and toolbars.
public struct MobileIconButton: View {
  @Environment(\.mobilePalette) private var palette

  public let systemImage: String
  public let accessibilityLabel: String
  public let tone: MobileTone?
  public let size: CGFloat
  public let action: () -> Void

  public init(
    systemImage: String,
    accessibilityLabel: String,
    tone: MobileTone? = nil,
    size: CGFloat = 34,
    action: @escaping () -> Void
  ) {
    self.systemImage = systemImage
    self.accessibilityLabel = accessibilityLabel
    self.tone = tone
    self.size = size
    self.action = action
  }

  public var body: some View {
    Button(action: action) {
      Image(systemName: systemImage)
        .font(.system(size: 14, weight: .semibold))
        .foregroundStyle(tone.map { palette.ink(for: $0) } ?? palette.colorContent)
        .frame(width: size, height: size)
        .background(
          tone.map { palette.surface(for: $0) } ?? palette.colorSurfaceMuted,
          in: Circle()
        )
        .overlay(
          Circle()
            .strokeBorder(
              tone.map { palette.hairline(for: $0) } ?? palette.separator,
              lineWidth: 1
            )
        )
    }
    .buttonStyle(.plain)
    .accessibilityLabel(accessibilityLabel)
  }
}
