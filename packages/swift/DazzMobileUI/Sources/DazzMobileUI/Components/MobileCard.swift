import SwiftUI

/// Visual elevation and border treatment for ``MobileCard``.
public enum MobileCardVariant: Hashable, Sendable {
  /// Standard inset grouped card surface with subtle hairline border.
  case grouped
  /// Raised floating card with gentle shadow for focus items.
  case elevated
  /// Soft semantic wash with matching hairline border.
  case tinted(MobileTone)
  /// Surface card framed with a strong semantic outline (e.g. pending approvals).
  case outlined(MobileTone, lineWidth: CGFloat = 1.5)
}

/// Native-feeling inset grouped or elevated card container styled with ``Palette`` roles.
public struct MobileCard<Content: View>: View {
  @Environment(\.mobilePalette) private var palette

  public let variant: MobileCardVariant
  public let padding: CGFloat
  public let cornerRadius: CGFloat
  public let borderColor: Color?
  @ViewBuilder public let content: () -> Content

  public init(
    variant: MobileCardVariant = .grouped,
    padding: CGFloat = 14,
    cornerRadius: CGFloat = 16,
    borderColor: Color? = nil,
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.variant = variant
    self.padding = padding
    self.cornerRadius = cornerRadius
    self.borderColor = borderColor
    self.content = content
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      content()
    }
    .padding(padding)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(
      backgroundColor,
      in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
    )
    .overlay(
      RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        .strokeBorder(resolvedBorderColor, lineWidth: strokeWidth)
    )
    .shadow(
      color: shadowColor,
      radius: shadowRadius,
      x: 0,
      y: shadowYOffset
    )
  }

  private var backgroundColor: Color {
    switch variant {
    case .grouped:
      return palette.colorSurfaceMuted
    case .elevated:
      return palette.colorSurfaceOverlay
    case let .tinted(tone):
      return palette.surface(for: tone)
    case .outlined:
      return palette.colorSurfaceOverlay
    }
  }

  private var resolvedBorderColor: Color {
    if let borderColor {
      return borderColor
    }
    switch variant {
    case .grouped:
      return palette.separator
    case .elevated:
      return palette.hairlineStrong
    case let .tinted(tone):
      return palette.hairline(for: tone)
    case let .outlined(tone, _):
      return palette.fill(for: tone)
    }
  }

  private var strokeWidth: CGFloat {
    if case let .outlined(_, width) = variant {
      return width
    }
    return 1
  }

  private var shadowColor: Color {
    switch variant {
    case .elevated, .outlined:
      return Color.black.opacity(palette.isDark ? 0.34 : 0.08)
    case .grouped, .tinted:
      return .clear
    }
  }

  private var shadowRadius: CGFloat {
    switch variant {
    case .elevated, .outlined: return 14
    case .grouped, .tinted: return 0
    }
  }

  private var shadowYOffset: CGFloat {
    switch variant {
    case .elevated, .outlined: return 6
    case .grouped, .tinted: return 0
    }
  }
}

/// Compact uppercase section label paired with ``MobileCard`` groups.
public struct MobileSectionHeader<Trailing: View>: View {
  @Environment(\.mobilePalette) private var palette

  public let title: String
  @ViewBuilder public let trailing: () -> Trailing

  public init(_ title: String, @ViewBuilder trailing: @escaping () -> Trailing) {
    self.title = title
    self.trailing = trailing
  }

  public var body: some View {
    HStack(alignment: .center, spacing: 6) {
      Text(title.uppercased())
        .font(.caption2.weight(.semibold))
        .foregroundStyle(palette.colorContentSubtle)
        .tracking(0.4)
      Spacer(minLength: 4)
      trailing()
    }
    .padding(.horizontal, 4)
  }
}

public extension MobileSectionHeader where Trailing == EmptyView {
  init(_ title: String) {
    self.init(title) { EmptyView() }
  }
}
