/// Compact semantic status pill badge.
public struct Badge {
  let text: String
  let tone: MobileTone
  let containerColor: UInt32?
  let contentColor: UInt32?

  public init(
    _ text: String,
    tone: MobileTone = .accent,
    containerColor: UInt32? = nil,
    contentColor: UInt32? = nil
  ) {
    self.text = text
    self.tone = tone
    self.containerColor = containerColor
    self.contentColor = contentColor
  }
}
