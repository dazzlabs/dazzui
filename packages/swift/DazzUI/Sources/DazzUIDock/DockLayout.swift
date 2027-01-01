import NativeAPI

public enum DockLayoutError: Error, Equatable {
  case invalidLayout
}

public enum DockEdge: String, CaseIterable { case left, right, top, bottom, center }
public enum DockAxis: String, Codable { case horizontal, vertical }
public indirect enum DockNode: Codable, Equatable {
  case tabs([String], active: String)
  case split(DockAxis, Double, DockNode, DockNode)

  private enum Key: String, CodingKey { case tabs, active, axis, percent, first, second }
  public init(from decoder: Decoder) throws {
    let input = try decoder.container(keyedBy: Key.self)
    if input.contains(.tabs) && !input.contains(.axis) {
      self = .tabs(
        try input.decode([String].self, forKey: .tabs),
        active: try input.decode(String.self, forKey: .active))
    } else {
      guard !input.contains(.tabs) else { throw DockLayoutError.invalidLayout }
      self = .split(
        try input.decode(DockAxis.self, forKey: .axis),
        try input.decode(Double.self, forKey: .percent),
        try input.decode(DockNode.self, forKey: .first),
        try input.decode(DockNode.self, forKey: .second))
    }
  }
  public func encode(to encoder: Encoder) throws {
    var output = encoder.container(keyedBy: Key.self)
    switch self {
    case .tabs(let tabs, let active):
      try output.encode(tabs, forKey: .tabs)
      try output.encode(active, forKey: .active)
    case .split(let axis, let percent, let first, let second):
      try output.encode(axis, forKey: .axis)
      try output.encode(percent, forKey: .percent)
      try output.encode(first, forKey: .first)
      try output.encode(second, forKey: .second)
    }
  }
  var groups: [[String]] {
    switch self {
    case .tabs(let tabs, _): return [tabs]
    case .split(_, _, let first, let second): return first.groups + second.groups
    }
  }
  func valid(depth: Int) -> Bool {
    guard depth <= 32 else { return false }
    switch self {
    case .tabs(let tabs, let active): return tabs.contains(active)
    case .split(_, let percent, let first, let second):
      return (15...85).contains(percent) && first.valid(depth: depth + 1)
        && second.valid(depth: depth + 1)
    }
  }
  public func moving(_ id: String, to target: String, edge: DockEdge) -> DockNode {
    let ids = groups.flatMap { $0 }
    guard id != target, ids.contains(id), ids.contains(target) else { return self }
    func visit(_ node: DockNode) -> DockNode? {
      switch node {
      case .split(let axis, let p, let a, let b):
        let first = visit(a)
        let second = visit(b)
        if let first, let second { return .split(axis, p, first, second) }
        return first ?? second
      case .tabs(let items, let active):
        let tabs = items.filter { $0 != id }
        guard let first = tabs.first else { return nil }
        let rest = DockNode.tabs(tabs, active: active == id ? first : active)
        guard tabs.contains(target) else { return rest }
        if edge == .center { return .tabs(tabs + [id], active: id) }
        let before = edge == .top || edge == .left
        let panel = DockNode.tabs([id], active: id)
        return .split(
          edge == .top || edge == .bottom ? .vertical : .horizontal, 50, before ? panel : rest,
          before ? rest : panel)
      }
    }
    return visit(self) ?? self
  }
}

public struct DockLayout: Codable, Equatable {
  public private(set) var version: Int
  public var root: DockNode
  public var bottomOpen: Bool
  public var bottomPercent: Double
  public init(root: DockNode, bottomOpen: Bool = false, bottomPercent: Double = 30) {
    version = 1
    self.root = root
    self.bottomOpen = bottomOpen
    self.bottomPercent = bottomPercent
  }
  public func encode() throws -> [UInt8] {
    try NativeJSON.encode(self)
  }
  public static func restore<Bytes: Sequence>(_ data: Bytes, panels: Set<String>) throws -> Self
  where Bytes.Element == UInt8 {
    let value = try NativeJSON.decode(Self.self, from: data)
    let ids = value.root.groups.flatMap { $0 }
    guard value.version == 1, (15...85).contains(value.bottomPercent), value.root.valid(depth: 0),
      ids.count == panels.count, Set(ids) == panels
    else { throw DockLayoutError.invalidLayout }
    return value
  }
}
