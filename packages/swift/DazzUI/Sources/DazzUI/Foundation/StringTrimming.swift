extension StringProtocol {
  var trimmedWhitespace: String {
    trimmed(where: \.isWhitespace)
  }

  var trimmedHorizontalWhitespace: String {
    trimmed { $0.isWhitespace && !$0.isNewline }
  }

  private func trimmed(where skip: (Character) -> Bool) -> String {
    guard let start = firstIndex(where: { !skip($0) }),
      let end = lastIndex(where: { !skip($0) })
    else { return "" }
    return String(self[start...end])
  }
}
