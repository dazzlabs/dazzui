#if os(macOS)
  import SwiftUI

  /// The nested Text keeps SwiftUI.Text unambiguous for clients.
  public enum Typography {
    public enum Tone: Sendable {
      case `default`, secondary, muted, danger
      func color(_ v: ThemeVariables) -> Color {
        switch self {
        case .default: v.colorContent
        case .secondary: v.colorContentSecondary
        case .muted: v.colorContentMuted
        case .danger: v.dangerText
        }
      }
    }
    public enum Size: Sendable { case small, medium, large }
    public struct Text: View {
      private let content: String
      private let size: Size
      private let tone: Tone
      private let lines: Int?
      private let digits: Bool
      fileprivate var heading = false
      @Environment(\.theme) private var theme
      public init(
        _ content: String, size: Size = .medium, tone: Tone = .default, truncate: Bool = false,
        lineClamp: Int? = nil, tabularNums: Bool = false
      ) {
        self.content = content
        self.size = size
        self.tone = tone
        lines = truncate ? 1 : lineClamp.map { max(1, $0) }
        digits = tabularNums
      }
      public var body: some View {
        let v = theme.vars
        let face: TypeStyle =
          switch size {
          case .small: heading ? v.headlineSmall : v.bodySmall
          case .medium: heading ? v.headlineMedium : v.bodyMedium
          case .large: heading ? v.headlineLarge : v.bodyLarge
          }
        (digits
          ? PlatformTypography.tabularText(content, face: face)
          : SwiftUI.Text(content).font(face.font))
          .foregroundStyle(tone.color(v)).lineLimit(lines)
          .proseLineBox(face)
          .accessibilityAddTraits(heading ? .isHeader : [])
      }
    }
    public struct Heading: View {
      private var text: Text
      public init(
        _ content: String, size: Size = .medium, tone: Tone = .default, truncate: Bool = false,
        lineClamp: Int? = nil, tabularNums: Bool = false
      ) {
        text = Text(
          content, size: size, tone: tone, truncate: truncate, lineClamp: lineClamp,
          tabularNums: tabularNums)
        text.heading = true
      }
      public var body: some View { text }
    }
  }
#endif
