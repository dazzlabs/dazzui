/// Resolve selections at render time without mutating the caller's model.
struct MobilePickerSelection {
  let index: Int?
  let select: (Int) -> Void

  init(
    count: Int,
    selected: Int,
    enabled: Bool = true,
    disabledIndices: Set<Int> = [],
    onSelect: @escaping (Int) -> Void
  ) {
    let current = count > 0 ? min(max(0, selected), count - 1) : nil
    index = current
    select = { next in
      guard enabled, next >= 0, next < count, !disabledIndices.contains(next), next != current else { return }
      onSelect(next)
    }
  }
}

#if !DAZZ_PROBE_COMPOSE && !DAZZ_PROBE_ARKUI && canImport(SwiftUI)
import SwiftUI

extension MobilePickerSelection {
  var binding: SwiftUI.Binding<Int?> {
    SwiftUI.Binding(get: { index }, set: { next in
      if let next { select(next) }
    })
  }
}
#endif
