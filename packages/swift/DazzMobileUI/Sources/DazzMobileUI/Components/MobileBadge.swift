import SwiftUI

/// Visual recipe for ``MobileBadge``.
public enum MobileBadgeVariant: String, CaseIterable, Hashable, Sendable {
  case tinted
  case filled
  case outlined
  case subtle
}

/// Shape style for ``MobileBadge``.
public enum MobileBadgeShape: String, CaseIterable, Hashable, Sendable {
  case capsule
  case rounded
}

/// Compact semantic status indicator dot.
public struct MobileStatusDot: View {
  @Environment(\.mobilePalette) private var palette

  public let tone: MobileTone
  public let size: CGFloat

  public init(tone: MobileTone, size: CGFloat = 7) {
    self.tone = tone
    self.size = size
  }

  public var body: some View {
    Circle()
      .fill(palette.fill(for: tone))
      .frame(width: size, height: size)
  }
}

/// Semantic annotation pill or rounded tag powered by ``Palette``.
public struct MobileBadge: View {
  @Environment(\.mobilePalette) private var palette

  public let text: String?
  public let tone: MobileTone
  public let variant: MobileBadgeVariant
  public let shape: MobileBadgeShape
  public let systemImage: String?
  public let showDot: Bool
  public let monospaced: Bool

  public init(
    _ text: String? = nil,
    tone: MobileTone = .neutral,
    variant: MobileBadgeVariant = .tinted,
    shape: MobileBadgeShape = .capsule,
    systemImage: String? = nil,
    showDot: Bool = false,
    monospaced: Bool = false
  ) {
    self.text = text
    self.tone = tone
    self.variant = variant
    self.shape = shape
    self.systemImage = systemImage
    self.showDot = showDot
    self.monospaced = monospaced
  }

  public var body: some View {
    let content = HStack(spacing: 4) {
      if showDot {
        Circle()
          .fill(dotColor)
          .frame(width: 6, height: 6)
      }
      if let systemImage {
        Image(systemName: systemImage)
          .font(.caption2.weight(.semibold))
      }
      if let text, !text.isEmpty {
        Text(text)
          .font(monospaced ? .caption2.weight(.semibold).monospaced() : .caption2.weight(.semibold))
          .lineLimit(1)
      }
    }
    .foregroundStyle(foregroundColor)
    .padding(.horizontal, horizontalPadding)
    .padding(.vertical, shape == .capsule ? 3.5 : 2.5)

    if shape == .capsule {
      content
        .background(backgroundColor, in: Capsule())
        .overlay(
          Capsule()
            .strokeBorder(strokeColor, lineWidth: strokeWidth)
        )
    } else {
      content
        .background(backgroundColor, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay(
          RoundedRectangle(cornerRadius: 6, style: .continuous)
            .strokeBorder(strokeColor, lineWidth: strokeWidth)
        )
    }
  }

  private var horizontalPadding: CGFloat {
    if text == nil || text?.isEmpty == true {
      return 6
    }
    return shape == .capsule ? 8 : 6.5
  }

  private var foregroundColor: Color {
    switch variant {
    case .filled:
      return palette.onFill(for: tone)
    case .tinted, .outlined:
      return palette.ink(for: tone)
    case .subtle:
      return palette.colorContentSecondary
    }
  }

  private var dotColor: Color {
    switch variant {
    case .filled:
      return palette.onFill(for: tone)
    case .tinted, .outlined, .subtle:
      return palette.fill(for: tone)
    }
  }

  private var backgroundColor: Color {
    switch variant {
    case .filled:
      return palette.fill(for: tone)
    case .tinted:
      return palette.surface(for: tone)
    case .outlined:
      return palette.surface(for: tone)
    case .subtle:
      return palette.colorSurfaceInset
    }
  }

  private var strokeColor: Color {
    switch variant {
    case .outlined:
      return palette.hairline(for: tone)
    case .subtle:
      return palette.separator
    case .tinted, .filled:
      return .clear
    }
  }

  private var strokeWidth: CGFloat {
    switch variant {
    case .outlined, .subtle:
      return 0.75
    case .tinted, .filled:
      return 0
    }
  }
}
