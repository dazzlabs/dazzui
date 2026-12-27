/// Open an HTTPS URL or offer it to the system share sheet.
public struct WebLink {
  let label: String
  let url: String
  let share: Bool

  public init(_ label: String, url: String, share: Bool = false) {
    self.label = label
    self.url = url
    self.share = share
  }
}
