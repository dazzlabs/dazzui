import SwiftUI

/// Compact semantic notice, status, or warning strip.
public struct MobileBanner<Trailing: View>: View {
  @Environment(\.mobilePalette) private var palette

  public let tone: MobileTone
  public let systemImage: String?
  public let title: String
  public let subtitle: String?
  @ViewBuilder public let trailing: () -> Trailing

  public init(
    tone: MobileTone,
    systemImage: String? = nil,
    title: String,
    subtitle: String? = nil,
    @ViewBuilder trailing: @escaping () -> Trailing
  ) {
    self.tone = tone
    self.systemImage = systemImage
    self.title = title
    self.subtitle = subtitle
    self.trailing = trailing
  }

  public var body: some View {
    HStack(alignment: subtitle == nil ? .center : .top, spacing: 8) {
      if let systemImage {
        Image(systemName: systemImage)
          .font(.footnote.weight(.semibold))
          .foregroundStyle(palette.ink(for: tone))
          .padding(.top, subtitle == nil ? 0 : 1)
      }

      VStack(alignment: .leading, spacing: 2) {
        Text(title)
          .font(.caption.weight(.semibold))
          .foregroundStyle(palette.ink(for: tone))
        if let subtitle, !subtitle.isEmpty {
          Text(subtitle)
            .font(.caption2)
            .foregroundStyle(palette.colorContentSecondary)
            .lineLimit(2)
        }
      }

      Spacer(minLength: 4)
      trailing()
    }
    .padding(.horizontal, 12)
    .padding(.vertical, 9)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(
      palette.surface(for: tone),
      in: RoundedRectangle(cornerRadius: 12, style: .continuous)
    )
    .overlay(
      RoundedRectangle(cornerRadius: 12, style: .continuous)
        .strokeBorder(palette.hairline(for: tone), lineWidth: 1)
    )
  }
}

public extension MobileBanner where Trailing == EmptyView {
  init(
    tone: MobileTone,
    systemImage: String? = nil,
    title: String,
    subtitle: String? = nil
  ) {
    self.init(tone: tone, systemImage: systemImage, title: title, subtitle: subtitle) {
      EmptyView()
    }
  }
}

/// Monospaced command or file target strip for quick scanning on mobile cards.
public struct MobileCodeStrip: View {
  @Environment(\.mobilePalette) private var palette

  public let text: String
  public let systemImage: String?
  public let tone: MobileTone?
  public let lineLimit: Int

  public init(
    _ text: String,
    systemImage: String? = nil,
    tone: MobileTone? = nil,
    lineLimit: Int = 2
  ) {
    self.text = text
    self.systemImage = systemImage
    self.tone = tone
    self.lineLimit = lineLimit
  }

  public var body: some View {
    HStack(spacing: 6) {
      if let systemImage {
        Image(systemName: systemImage)
          .font(.caption2.weight(.semibold))
          .foregroundStyle(tone.map { palette.ink(for: $0) } ?? palette.colorContentSubtle)
      }
      Text(text)
        .font(.caption.monospaced())
        .foregroundStyle(palette.colorContent)
        .lineLimit(lineLimit)
        .truncationMode(.middle)
      Spacer(minLength: 0)
    }
    .padding(.horizontal, 10)
    .padding(.vertical, 7.5)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(
      tone.map { palette.surface(for: $0) } ?? palette.colorSurfaceInset,
      in: RoundedRectangle(cornerRadius: 10, style: .continuous)
    )
    .overlay(
      RoundedRectangle(cornerRadius: 10, style: .continuous)
        .strokeBorder(
          tone.map { palette.hairline(for: $0) } ?? palette.separator,
          lineWidth: 0.75
        )
    )
  }
}

/// Clean capsule progress meter bar with deterministic geometry across platforms.
public struct MobileMeterBar: View {
  @Environment(\.mobilePalette) private var palette

  public let fraction: Double
  public let tone: MobileTone
  public let height: CGFloat

  public init(
    fraction: Double,
    tone: MobileTone = .accent,
    height: CGFloat = 6
  ) {
    self.fraction = fraction
    self.tone = tone
    self.height = height
  }

  private var clamped: CGFloat {
    CGFloat(min(max(fraction, 0), 1))
  }

  public var body: some View {
    GeometryReader { proxy in
      ZStack(alignment: .leading) {
        Capsule()
          .fill(palette.colorSurfaceInset)
        Capsule()
          .fill(palette.fill(for: tone))
          .frame(width: max(clamped > 0 ? height : 0, proxy.size.width * clamped))
      }
    }
    .frame(height: height)
  }
}
