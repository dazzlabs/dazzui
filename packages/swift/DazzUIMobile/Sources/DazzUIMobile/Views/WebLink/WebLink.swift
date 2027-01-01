import Foundation
import struct NativeAPI.ShareContent
import class NativeAPI.ShareManager
import class NativeAPI.UrlOpener

/// Open an HTTPS URL or offer it to the system share sheet.
public struct WebLink {
  let label: String
  let destination: String?
  let share: Bool

  public init(_ label: String, url: String, share: Bool = false) {
    self.label = label
    if let link = URL(string: url), link.scheme?.lowercased() == "https",
      let host = link.host, !host.isEmpty
    {
      self.destination = link.absoluteString
    } else {
      self.destination = nil
    }
    self.share = share
  }

  var isAvailable: Bool {
    destination != nil && (share ? ShareManager.shared.isSupported() : UrlOpener.shared.isSupported())
  }

  func activate() {
    guard let destination, isAvailable else { return }
    if share {
      ShareManager.shared.share(ShareContent(url: destination)) { _ in }
    } else {
      UrlOpener.shared.openAsync(destination) { _ in }
    }
  }
}
