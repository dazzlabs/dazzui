import DazzUI
import SwiftUI
import XCTest

final class OverlayLayoutTests: XCTestCase {
  private func nodes(_ node: Element) -> [Element] {
    [node] + node.children.flatMap(nodes)
  }

  private func absoluteFrames(_ node: Element) -> [(Element, CGRect)] {
    nodes(node).map {
      (
        $0,
        CGRect(
          x: $0.frame.minX,
          y: $0.frame.minY,
          width: $0.frame.width,
          height: $0.frame.height
        )
      )
    }
  }

  @MainActor
  private func settledTree(_ renderer: Renderer, turns: Int = 12, step: TimeInterval = 0.01) throws -> Element {
    for _ in 0..<turns {
      RunLoop.main.run(until: Date().addingTimeInterval(step))
      renderer.renderIfNeeded()
    }
    return try XCTUnwrap(renderer.tree)
  }

  private func button(titled title: String, in root: Element) -> Element? {
    nodes(root).first {
      ($0.kind == .styledButton || $0.kind == .button)
        && nodes($0).contains { $0.kind == .text && $0.props.text == title }
    }
  }

  private func center(of element: Element, in root: Element) throws -> CGPoint {
    let match = try XCTUnwrap(absoluteFrames(root).first { $0.0.id == element.id })
    return CGPoint(x: match.1.midX, y: match.1.midY)
  }

  @MainActor
  func testTooltipHoverSweepOcclusionAndCleanup() throws {
    StateRegistry.shared.reset()

    struct TooltipHarness: View {
      @State private var showModal = false

      var body: some View {
        VStack(alignment: .leading, spacing: 16) {
          HStack(spacing: 12) {
            Tooltip("TIP-A", side: .bottom, delay: 0, closeDelay: 0) {
              DazzUI.Button("Button A") {}
            }
            Tooltip("TIP-B", side: .bottom, delay: 0, closeDelay: 0) {
              DazzUI.Button("Button B") {}
            }
            DazzUI.Button("Open Modal") { showModal = true }
          }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .dialog(isPresented: $showModal) {
          Dialog {
            DialogHeader("Blocking Modal")
            DialogBody {
              Text("Modal covers tooltips")
            }
            DialogFooter {
              DazzUI.Button("Dismiss Modal") { showModal = false }
            }
          }
        }
        .theme(.cobaltLight)
        .overlayHost()
      }
    }

    let backend = FakeBackend()
    let renderer = Renderer(
      backend: backend,
      root: AnyView(TooltipHarness()),
      size: Size(width: 640, height: 480)
    )
    renderer.mount()
    defer { renderer.unmount() }

    let initial = try settledTree(renderer)
    XCTAssertFalse(nodes(initial).contains { $0.props.text == "TIP-A" })
    XCTAssertFalse(nodes(initial).contains { $0.props.text == "TIP-B" })

    let buttonA = try XCTUnwrap(button(titled: "Button A", in: initial))
    let buttonB = try XCTUnwrap(button(titled: "Button B", in: initial))
    let openModal = try XCTUnwrap(button(titled: "Open Modal", in: initial))
    let centerA = try center(of: buttonA, in: initial)
    let centerB = try center(of: buttonB, in: initial)

    // Hover A -> TIP-A appears.
    renderer.input(event: 1, point: centerA)
    let afterHoverA = try settledTree(renderer, turns: 15, step: 0.01)
    let tipA = try XCTUnwrap(nodes(afterHoverA).first { $0.props.text == "TIP-A" })
    XCTAssertGreaterThan(tipA.frame.width, 0)
    XCTAssertGreaterThan(tipA.frame.height, 0)
    XCTAssertFalse(nodes(afterHoverA).contains { $0.props.text == "TIP-B" })

    // Sweep hover to B -> TIP-A cleans up after close transition and TIP-B appears.
    renderer.input(event: 1, point: centerB)
    let afterHoverB = try settledTree(renderer, turns: 35, step: 0.015)
    let tipB = try XCTUnwrap(nodes(afterHoverB).first { $0.props.text == "TIP-B" })
    XCTAssertGreaterThan(tipB.frame.width, 0)
    XCTAssertGreaterThan(tipB.frame.height, 0)
    XCTAssertFalse(nodes(afterHoverB).contains { $0.props.text == "TIP-A" })

    // Open a modal dialog over the window and move pointer over the modal -> TIP-B is occluded and cleaned up.
    backend.tap(openModal.id)
    _ = try settledTree(renderer, turns: 10, step: 0.01)
    renderer.input(event: 1, point: centerB)
    let occludedTree = try settledTree(renderer, turns: 35, step: 0.015)
    XCTAssertTrue(nodes(occludedTree).contains { $0.props.text == "Blocking Modal" })
    XCTAssertFalse(nodes(occludedTree).contains { $0.props.text == "TIP-B" })

    // Pointer exit leaves no stale tooltips mounted.
    renderer.input(event: 10, point: centerB)
    let exitedTree = try settledTree(renderer, turns: 15, step: 0.01)
    XCTAssertFalse(nodes(exitedTree).contains { $0.props.text == "TIP-A" })
    XCTAssertFalse(nodes(exitedTree).contains { $0.props.text == "TIP-B" })
  }

  @MainActor
  func testMenuSheetAndPopoverFitContentGeometry() throws {
    StateRegistry.shared.reset()

    struct FittingOverlaysHarness: View {
      var body: some View {
        HStack(spacing: 24) {
          DazzUI.Menu(
            items: [
              MenuItem("Item 1"),
              MenuItem("Item 2"),
              MenuItem("Item 3"),
            ],
            side: .bottom,
            align: .start
          ) { state in
            DazzUI.Button("Open Menu") { state.toggle() }
          }

          Popover(
            title: "Inspector",
            description: "Compact summary",
            side: .bottom,
            align: .start
          ) { state in
            DazzUI.Button("Open Popover") { state.toggle() }
          } content: {
            Text("Popover body line")
          }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .menuPresentation(.custom)
        .theme(.cobaltLight)
        .overlayHost()
      }
    }

    let backend = FakeBackend()
    let renderer = Renderer(
      backend: backend,
      root: AnyView(FittingOverlaysHarness()),
      size: Size(width: 640, height: 500)
    )
    renderer.mount()
    defer { renderer.unmount() }

    let initial = try settledTree(renderer)
    XCTAssertFalse(nodes(initial).contains { $0.props.text == "Item 1" })
    XCTAssertFalse(nodes(initial).contains { $0.props.text == "Inspector" })

    // Open MenuSheet and verify it shrinks from the 320pt maxHeight to fit its 3 rows.
    let menuTrigger = try XCTUnwrap(button(titled: "Open Menu", in: initial))
    backend.tap(menuTrigger.id)
    let withMenu = try settledTree(renderer, turns: 16, step: 0.01)
    for label in ["Item 1", "Item 2", "Item 3"] {
      let item = try XCTUnwrap(nodes(withMenu).first { $0.props.text == label })
      XCTAssertGreaterThan(item.frame.width, 0)
      XCTAssertGreaterThan(item.frame.height, 0)
    }
    let menuScroll = try XCTUnwrap(nodes(withMenu).first { $0.kind == .scroll })
    XCTAssertGreaterThan(menuScroll.frame.height, 50)
    XCTAssertLessThan(
      menuScroll.frame.height,
      200,
      "3-item MenuSheet must fit its content height rather than staying at the 320pt maxHeight"
    )

    // Close menu, then open Popover and verify its content fits cleanly.
    backend.tap(menuTrigger.id)
    let afterMenuClose = try settledTree(renderer, turns: 12, step: 0.01)
    let popoverTrigger = try XCTUnwrap(button(titled: "Open Popover", in: afterMenuClose))
    backend.tap(popoverTrigger.id)
    let withPopover = try settledTree(renderer, turns: 16, step: 0.01)
    let titleNode = try XCTUnwrap(nodes(withPopover).first { $0.props.text == "Inspector" })
    let bodyNode = try XCTUnwrap(nodes(withPopover).first { $0.props.text == "Popover body line" })
    XCTAssertGreaterThan(titleNode.frame.width, 0)
    XCTAssertGreaterThan(bodyNode.frame.width, 0)
    let titleFrame = try XCTUnwrap(absoluteFrames(withPopover).first { $0.0.id == titleNode.id }?.1)
    let bodyFrame = try XCTUnwrap(absoluteFrames(withPopover).first { $0.0.id == bodyNode.id }?.1)
    XCTAssertGreaterThan(bodyFrame.minY, titleFrame.minY)
    XCTAssertLessThan(bodyFrame.maxY - titleFrame.minY, 200)
  }

  @MainActor
  func testDialogOpenAndCloseViaOverlayHost() throws {
    StateRegistry.shared.reset()

    @MainActor
    final class SceneState: ObservableObject {
      @Published var selected = "list"
    }

    struct DialogCloseButton: View {
      @Environment(\.closeOverlay) private var closeOverlay

      var body: some View {
        DazzUI.Button("Close Dialog") { closeOverlay?() }
      }
    }

    struct DialogHostHarness: View {
      @ObservedObject var scene: SceneState
      @State private var dialogOpen = false

      var body: some View {
        VStack(alignment: .leading, spacing: 12) {
          DazzUI.Button("Rename...") { dialogOpen = true }
          DazzUI.Button(scene.selected == "board" ? "Board-ON" : "Board") {
            scene.selected = "board"
          }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .dialog(isPresented: $dialogOpen) {
          Dialog {
            DialogHeader("Rename project")
            DialogBody {
              Text("Enter a new name")
            }
            DialogFooter {
              DialogCloseButton()
            }
          }
        }
        .theme(.cobaltLight)
        .overlayHost()
      }
    }

    let scene = SceneState()
    let backend = FakeBackend()
    let renderer = Renderer(
      backend: backend,
      root: AnyView(DialogHostHarness(scene: scene)),
      size: Size(width: 640, height: 480)
    )
    renderer.mount()
    defer { renderer.unmount() }

    let initial = try settledTree(renderer)
    XCTAssertFalse(nodes(initial).contains { $0.props.text == "Rename project" })

    // Open dialog via overlayHost.
    let renameButton = try XCTUnwrap(button(titled: "Rename...", in: initial))
    backend.tap(renameButton.id)
    let opened = try settledTree(renderer, turns: 16, step: 0.01)
    let header = try XCTUnwrap(nodes(opened).first { $0.props.text == "Rename project" })
    XCTAssertGreaterThan(header.frame.width, 0)
    XCTAssertGreaterThan(header.frame.height, 0)
    XCTAssertTrue(nodes(opened).contains { $0.props.text == "Enter a new name" })

    // Close dialog via \.closeOverlay environment action.
    let closeButton = try XCTUnwrap(button(titled: "Close Dialog", in: opened))
    backend.tap(closeButton.id)
    let closed = try settledTree(renderer, turns: 35, step: 0.015)
    XCTAssertFalse(nodes(closed).contains { $0.props.text == "Rename project" })

    // Host content remains interactive after dialog dismissal.
    let boardButton = try XCTUnwrap(button(titled: "Board", in: closed))
    backend.tap(boardButton.id)
    let updated = try settledTree(renderer, turns: 10, step: 0.01)
    XCTAssertEqual(scene.selected, "board")
    XCTAssertTrue(nodes(updated).contains { $0.props.text == "Board-ON" })
  }

  @MainActor
  func testTwoSmallRealTreeVirtualListsPreserveSeparateIntrinsicHeights() throws {
    StateRegistry.shared.reset()

    let eightRows = (0..<8).map { TreeNode(id: "row-\($0)", label: "Row-\($0)") }
    let fourRows = (0..<4).map { TreeNode(id: "short-\($0)", label: "Short-\($0)") }

    struct DualTreeHarness: View {
      let eightRows: [TreeNode]
      let fourRows: [TreeNode]

      var body: some View {
        ScrollView {
          VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 8) {
              Card {
                Tree(items: eightRows, size: .medium)
                  .frame(width: 320, alignment: .leading)
              }
              Text("ProseBelowTree")
            }

            VStack(alignment: .leading, spacing: 8) {
              Card {
                Tree(items: fourRows, size: .medium)
                  .frame(width: 320, alignment: .leading)
              }
              Text("ProseBelowShort")
            }
          }
          .padding(16)
          .frame(maxWidth: .infinity, alignment: .leading)
        }
        .theme(.cobaltLight)
      }
    }

    let renderer = Renderer(
      backend: FakeBackend(),
      root: AnyView(DualTreeHarness(eightRows: eightRows, fourRows: fourRows)),
      size: Size(width: 700, height: 800)
    )
    renderer.mount()
    defer { renderer.unmount() }

    let root = try settledTree(renderer)
    let frames = absoluteFrames(root)

    func rowSpan(prefix: String, count: Int) throws -> (minY: CGFloat, maxY: CGFloat) {
      let rowRects = try (0..<count).map { index -> CGRect in
        let label = "\(prefix)\(index)"
        let match = try XCTUnwrap(
          frames.first { $0.0.kind == .text && $0.0.props.text == label },
          "Missing tree row \(label)"
        )
        return match.1
      }
      let minY = try XCTUnwrap(rowRects.map(\.minY).min())
      let maxY = try XCTUnwrap(rowRects.map(\.maxY).max())
      return (minY, maxY)
    }

    let firstSpan = try rowSpan(prefix: "Row-", count: 8)
    let secondSpan = try rowSpan(prefix: "Short-", count: 4)
    let firstHeight = firstSpan.maxY - firstSpan.minY
    let secondHeight = secondSpan.maxY - secondSpan.minY

    XCTAssertGreaterThan(firstHeight, 0)
    XCTAssertGreaterThan(secondHeight, 0)
    XCTAssertGreaterThan(
      firstHeight,
      secondHeight * 1.6,
      "8-row Tree must preserve a distinctly taller intrinsic height than the 4-row Tree"
    )

    let proseBelowTree = try XCTUnwrap(
      frames.first { $0.0.kind == .text && $0.0.props.text == "ProseBelowTree" }?.1
    )
    let proseBelowShort = try XCTUnwrap(
      frames.first { $0.0.kind == .text && $0.0.props.text == "ProseBelowShort" }?.1
    )

    XCTAssertGreaterThanOrEqual(
      proseBelowTree.minY,
      firstSpan.maxY,
      "Prose below the 8-row Tree must not collide with the bottom of the Tree"
    )
    XCTAssertGreaterThanOrEqual(
      secondSpan.minY,
      proseBelowTree.maxY,
      "Second Tree must lay out below the first section's prose"
    )
    XCTAssertGreaterThanOrEqual(
      proseBelowShort.minY,
      secondSpan.maxY,
      "Prose below the 4-row Tree must not collide with the bottom of the Tree"
    )
  }

  @MainActor
  func testDescriptionListTwoColumnWrapsThirdItemToFirstColumn() throws {
    StateRegistry.shared.reset()

    struct DescriptionListHarness: View {
      var body: some View {
        DescriptionList(
          items: [
            DescriptionItem("First", "Value 1"),
            DescriptionItem("Second", "Value 2"),
            DescriptionItem("Third", "Value 3"),
          ],
          columns: 2
        )
        .padding(16)
        .frame(width: 480, alignment: .topLeading)
        .theme(.cobaltLight)
      }
    }

    let renderer = Renderer(
      backend: FakeBackend(),
      root: AnyView(DescriptionListHarness()),
      size: Size(width: 480, height: 240)
    )
    renderer.mount()
    defer { renderer.unmount() }

    let root = try settledTree(renderer)
    let frames = absoluteFrames(root)

    let first = try XCTUnwrap(
      frames.first { $0.0.kind == .text && $0.0.props.text == "First" }?.1
    )
    let second = try XCTUnwrap(
      frames.first { $0.0.kind == .text && $0.0.props.text == "Second" }?.1
    )
    let third = try XCTUnwrap(
      frames.first { $0.0.kind == .text && $0.0.props.text == "Third" }?.1
    )

    XCTAssertGreaterThan(second.minX, first.minX)
    XCTAssertEqual(third.minX, first.minX, accuracy: 1.0)
    XCTAssertGreaterThan(third.minY, first.minY)
  }
}
