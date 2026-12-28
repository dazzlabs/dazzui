import SwiftUI

/// Either a codegen-compiled scene or a native SwiftUI example view.
enum GalleryDemo {
  case scene(Scene)
  case native(@MainActor () -> AnyView)

  @MainActor
  @ViewBuilder
  func makeView() -> some View {
    switch self {
    case .scene(let scene):
      SceneView(scene: scene)
    case .native(let builder):
      #if os(macOS) || os(Windows) || os(Linux)
        // Keep a wide desktop control usable when the theme panel narrows
        // the stage. Flexible demos still receive the available width.
        ViewThatFits(in: .horizontal) {
          builder()
          ScrollView(.horizontal) { builder() }
            .fixedSize(horizontal: false, vertical: true)
        }
      #else
        builder()
      #endif
    }
  }
}

struct GalleryExample: Identifiable {
  let title: String
  let note: String?
  let demo: GalleryDemo

  var id: String { title }

  init(title: String, note: String? = nil, demo: GalleryDemo) {
    self.title = title
    self.note = note
    self.demo = demo
  }

  init<V: View>(
    title: String,
    note: String? = nil,
    @ViewBuilder _ builder: @escaping @MainActor () -> V
  ) {
    self.title = title
    self.note = note
    self.demo = .native { AnyView(builder()) }
  }
}

struct GalleryStory: Identifiable {
  let id: String
  let name: String
  let summary: String
  let preview: GalleryDemo
  let examples: [GalleryExample]

  init(_ compiled: Story, extraExamples: [GalleryExample] = []) {
    self.id = compiled.id
    self.name = compiled.name
    self.summary = compiled.summary
    self.preview = .scene(compiled.preview)
    self.examples =
      compiled.examples.map {
        GalleryExample(title: $0.title, note: $0.note, demo: .scene($0.demo))
      } + extraExamples
  }

  init<Preview: View>(
    id: String,
    name: String,
    summary: String,
    @ViewBuilder preview: @escaping @MainActor () -> Preview,
    examples: [GalleryExample]
  ) {
    self.id = id
    self.name = name
    self.summary = summary
    self.preview = .native { AnyView(preview()) }
    self.examples = examples
  }
}

struct GalleryStoryExtension {
  let id: String
  let examples: [GalleryExample]
}

/// Every component the SwiftUI gallery shows: the codegen-compiled stories
/// plus native SwiftUI stories for non-portable and desktop-only components.
enum GalleryStories {
  static let all: [GalleryStory] = {
    let extrasById = Dictionary(grouping: NativeStories.extensions, by: \.id)
      .mapValues { $0.flatMap(\.examples) }
    let compiled = Stories.all.map { story in
      GalleryStory(story, extraExamples: extrasById[story.id] ?? [])
    }
    return (compiled + NativeStories.all).sorted {
      $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
    }
  }()

  static func story(_ id: String?) -> GalleryStory? {
    all.first { $0.id == id }
  }

  /// The components a query leaves.
  static func matching(_ query: String = "") -> [GalleryStory] {
    let needle = query.trimmingCharacters(in: .whitespaces).lowercased()
    guard !needle.isEmpty else { return all }
    return all.filter {
      $0.id.contains(needle) || $0.name.lowercased().contains(needle)
        || $0.summary.lowercased().contains(needle)
        || $0.examples.contains { $0.title.lowercased().contains(needle) }
    }
  }
}
