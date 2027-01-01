import SwiftUI
import XCTest

@testable import DazzUI

final class ControlGeometryTests: XCTestCase {
  private func nodes(_ node: Element) -> [Element] { [node] + node.children.flatMap(nodes) }

  @MainActor
  private func settledTree(_ renderer: Renderer) throws -> Element {
    for _ in 0..<8 {
      RunLoop.main.run(until: Date().addingTimeInterval(0.01))
      renderer.renderIfNeeded()
    }
    return try XCTUnwrap(renderer.tree)
  }

  @MainActor
  private func click(_ renderer: Renderer, at point: CGPoint) {
    _ = renderer.input(event: 2, point: point)
    _ = renderer.input(event: 3, point: point)
  }

  @MainActor
  private func drag(_ renderer: Renderer, from start: CGPoint, to end: CGPoint) {
    _ = renderer.input(event: 2, point: start)
    _ = renderer.input(event: 1, point: end)
    _ = renderer.input(event: 3, point: end)
  }

  // MARK: - Slider thumb offset

  @MainActor
  private final class SliderModel: ObservableObject {
    @Published var value: Double

    init(_ value: Double) {
      self.value = value
    }
  }

  private struct SliderHarness: View {
    @ObservedObject var model: SliderModel

    var body: some View {
      DazzUI.Slider(value: $model.value, minimum: 0, maximum: 100, step: 1, size: .medium)
        .frame(width: 320)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .theme(.cobaltLight)
    }
  }

  @MainActor
  func testSliderThumbOffsetReflectsValueAndDrag() throws {
    StateRegistry.shared.reset()
    let model = SliderModel(40)
    let renderer = Renderer(
      backend: FakeBackend(),
      root: AnyView(SliderHarness(model: model)),
      size: Size(width: 400, height: 120)
    )
    renderer.mount()
    defer { renderer.unmount() }

    let thumbSize = Double(ThemeName.cobaltLight.variables.sliderMediumThumb)

    func thumbElement(in root: Element) throws -> Element {
      try XCTUnwrap(
        nodes(root).first {
          $0.kind == .shape
            && abs($0.frame.width - thumbSize) < 0.5
            && abs($0.frame.height - thumbSize) < 0.5
        }
      )
    }

    func trackElement(in root: Element) throws -> Element {
      try XCTUnwrap(
        nodes(root).first {
          $0.kind == .shape && abs($0.frame.width - 320) < 1.0 && $0.frame.height < thumbSize
        }
      )
    }

    let initialTree = try settledTree(renderer)
    let track = try trackElement(in: initialTree)
    let initialThumb = try thumbElement(in: initialTree)
    let expectedInitialMinX = track.frame.minX + track.frame.width * 0.4 - thumbSize / 2
    XCTAssertEqual(
      initialThumb.frame.minX,
      expectedInitialMinX,
      accuracy: 1.0,
      "Slider thumb .offset(x:) must position the thumb at 40% along the track"
    )

    let y = track.frame.minY + track.frame.height / 2
    let startPoint = CGPoint(x: initialThumb.frame.minX + thumbSize / 2, y: y)
    let targetPoint = CGPoint(x: track.frame.minX + track.frame.width * 0.8, y: y)
    drag(renderer, from: startPoint, to: targetPoint)

    let draggedTree = try settledTree(renderer)
    let draggedThumb = try thumbElement(in: draggedTree)
    XCTAssertEqual(model.value, 80, accuracy: 2.0)
    let expectedDraggedMinX = track.frame.minX + track.frame.width * (model.value / 100) - thumbSize / 2
    XCTAssertEqual(
      draggedThumb.frame.minX,
      expectedDraggedMinX,
      accuracy: 1.0,
      "Slider thumb .offset(x:) must track the updated value after drag"
    )
    XCTAssertGreaterThan(draggedThumb.frame.minX, initialThumb.frame.minX + 100)
  }

  // MARK: - Tree expand/collapse chevron rotation and clicks

  @MainActor
  private final class TreeModel: ObservableObject {
    @Published var selected: String?
    var toggled: [String] = []
    var expandedHistory: [[String]] = []
  }

  private struct TreeHarness: View {
    @ObservedObject var model: TreeModel
    let items: [TreeNode]

    var body: some View {
      DazzUI.Tree(
        items: items,
        selected: model.selected,
        onSelect: { model.selected = $0 },
        onToggle: { model.toggled.append($0) },
        onExpandedChange: { model.expandedHistory.append($0) }
      )
      .frame(width: 320, alignment: .topLeading)
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
      .theme(.cobaltLight)
    }
  }

  @MainActor
  func testTreeTwistyClickTogglesExpansionAndChevronRotationWithoutSelecting() throws {
    StateRegistry.shared.reset()
    let model = TreeModel()
    let items = [
      TreeNode(
        id: "folder",
        label: "Sources",
        children: [TreeNode(id: "file", label: "App.swift")]
      )
    ]
    let renderer = Renderer(
      backend: FakeBackend(),
      root: AnyView(TreeHarness(model: model, items: items)),
      size: Size(width: 400, height: 240)
    )
    renderer.mount()
    defer { renderer.unmount() }

    let vars = ThemeName.cobaltLight.variables
    let twistySize = Double(vars.spacing4)
    let leadingInset = Double(vars.spacing1)

    func rowElement(named label: String, in root: Element) throws -> Element {
      try XCTUnwrap(
        nodes(root).first {
          $0.kind == .styledButton && nodes($0).contains { $0.kind == .text && $0.props.text == label }
        }
      )
    }

    func hasRotatedChevron(in row: Element) -> Bool {
      nodes(row).contains { abs($0.props.rotation - 90) < 0.1 }
    }

    let collapsedTree = try settledTree(renderer)
    let collapsedRow = try rowElement(named: "Sources", in: collapsedTree)
    XCTAssertFalse(nodes(collapsedTree).contains { $0.props.text == "App.swift" })
    XCTAssertFalse(hasRotatedChevron(in: collapsedRow))

    let twistyCenter = CGPoint(
      x: collapsedRow.frame.minX + leadingInset + twistySize / 2,
      y: collapsedRow.frame.minY + collapsedRow.frame.height / 2
    )
    click(renderer, at: twistyCenter)

    let expandedTree = try settledTree(renderer)
    let expandedRow = try rowElement(named: "Sources", in: expandedTree)
    XCTAssertTrue(nodes(expandedTree).contains { $0.props.text == "App.swift" })
    XCTAssertTrue(
      hasRotatedChevron(in: expandedRow),
      "Expanded tree branch chevron must keep its 90-degree rotationEffect"
    )
    XCTAssertEqual(model.toggled, ["folder"])
    XCTAssertEqual(model.expandedHistory.last, ["folder"])
    XCTAssertNil(model.selected, "Clicking the twisty alone must not select the row")

    click(renderer, at: twistyCenter)

    let recollapsedTree = try settledTree(renderer)
    let recollapsedRow = try rowElement(named: "Sources", in: recollapsedTree)
    XCTAssertFalse(nodes(recollapsedTree).contains { $0.props.text == "App.swift" })
    XCTAssertFalse(hasRotatedChevron(in: recollapsedRow))
    XCTAssertEqual(model.toggled, ["folder", "folder"])
    XCTAssertEqual(model.expandedHistory.last, [])
    XCTAssertNil(model.selected)

    // Clicking the row label both selects and expands the branch.
    let labelNode = try XCTUnwrap(
      nodes(recollapsedRow).first { $0.kind == .text && $0.props.text == "Sources" }
    )
    let labelCenter = CGPoint(
      x: labelNode.frame.minX + labelNode.frame.width / 2,
      y: labelNode.frame.minY + labelNode.frame.height / 2
    )
    click(renderer, at: labelCenter)

    let selectedTree = try settledTree(renderer)
    let selectedRow = try rowElement(named: "Sources", in: selectedTree)
    XCTAssertEqual(model.selected, "folder")
    XCTAssertTrue(nodes(selectedTree).contains { $0.props.text == "App.swift" })
    XCTAssertTrue(hasRotatedChevron(in: selectedRow))
  }

  // MARK: - Splitter drag and double-click reset

  @MainActor
  private final class SplitterModel: ObservableObject {
    var history: [[CGFloat]] = []
  }

  private struct SplitterHarness: View {
    let model: SplitterModel

    var body: some View {
      DazzUI.Splitter(
        orientation: .horizontal,
        seam: .gutter,
        panels: [
          SplitterPanel(defaultSize: 50, minSize: 15, maxSize: 85) {
            Text("Leading")
              .frame(maxWidth: .infinity, maxHeight: .infinity)
          },
          SplitterPanel(defaultSize: 50, minSize: 15, maxSize: 85) {
            Text("Trailing")
              .frame(maxWidth: .infinity, maxHeight: .infinity)
          },
        ],
        onSizesChange: { model.history.append($0) }
      )
      .frame(width: 400, height: 200)
      .theme(.cobaltLight)
    }
  }

  @MainActor
  func testSplitterDragAndDoubleClickReset() throws {
    StateRegistry.shared.reset()
    let model = SplitterModel()
    let renderer = Renderer(
      backend: FakeBackend(),
      root: AnyView(SplitterHarness(model: model)),
      size: Size(width: 400, height: 200)
    )
    renderer.mount()
    defer { renderer.unmount() }

    let gutterWidth = Double(ThemeName.cobaltLight.variables.spacing2)
    let run = 400.0 - gutterWidth

    func leadingPanelFrame(in root: Element) throws -> Rect {
      let label = try XCTUnwrap(nodes(root).first { $0.kind == .text && $0.props.text == "Leading" })
      return label.frame
    }

    func seamCenter(forLeadingShare share: Double) -> CGPoint {
      let x = run * (share / 100.0) + gutterWidth / 2
      return CGPoint(x: x, y: 100)
    }

    let initialTree = try settledTree(renderer)
    let initialLeading = try leadingPanelFrame(in: initialTree)
    XCTAssertEqual(initialLeading.width, run * 0.5, accuracy: 2.0)

    // Drag the seam right by 80pt.
    let start = seamCenter(forLeadingShare: 50)
    let draggedEnd = CGPoint(x: start.x + 80, y: start.y)
    drag(renderer, from: start, to: draggedEnd)

    let draggedTree = try settledTree(renderer)
    let draggedShares = try XCTUnwrap(model.history.last)
    XCTAssertGreaterThan(draggedShares[0], 65)
    XCTAssertLessThan(draggedShares[1], 35)
    let draggedLeading = try leadingPanelFrame(in: draggedTree)
    XCTAssertGreaterThan(draggedLeading.width, initialLeading.width + 60)

    // A stationary double-click on the seam resets the pair to an even 50/50 split.
    let newCenter = seamCenter(forLeadingShare: Double(draggedShares[0]))
    click(renderer, at: newCenter)
    click(renderer, at: newCenter)

    let resetTree = try settledTree(renderer)
    let resetShares = try XCTUnwrap(model.history.last)
    XCTAssertEqual(Double(resetShares[0]), 50, accuracy: 1.0, "Double-clicking seam must reset leading share to 50%")
    XCTAssertEqual(Double(resetShares[1]), 50, accuracy: 1.0, "Double-clicking seam must reset trailing share to 50%")
    let resetLeading = try leadingPanelFrame(in: resetTree)
    XCTAssertEqual(resetLeading.width, run * 0.5, accuracy: 2.0)

    // A real drag followed by a single click must NOT trigger double-click reset.
    let secondStart = seamCenter(forLeadingShare: 50)
    let secondEnd = CGPoint(x: secondStart.x + 80, y: secondStart.y)
    drag(renderer, from: secondStart, to: secondEnd)
    let afterSecondDrag = try XCTUnwrap(model.history.last)
    XCTAssertGreaterThan(afterSecondDrag[0], 65)

    let afterSecondCenter = seamCenter(forLeadingShare: Double(afterSecondDrag[0]))
    click(renderer, at: afterSecondCenter)
    _ = try settledTree(renderer)

    let afterSingleClick = try XCTUnwrap(model.history.last)
    XCTAssertEqual(
      Double(afterSingleClick[0]),
      Double(afterSecondDrag[0]),
      accuracy: 1.0,
      "A moved drag followed by a single click must not trigger double-click reset"
    )
  }
}
