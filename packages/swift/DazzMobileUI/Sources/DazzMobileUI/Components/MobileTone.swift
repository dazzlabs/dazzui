import Foundation

/// Semantic emphasis colour role resolved against the active ``Palette``.
public enum MobileTone: String, CaseIterable, Hashable, Sendable {
  case neutral
  case accent
  case info
  case success
  case warning
  case danger
}
