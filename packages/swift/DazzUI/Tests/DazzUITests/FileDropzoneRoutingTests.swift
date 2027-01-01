import NativeAPI
import SwiftUI
import XCTest

@testable import DazzUI

@MainActor
private final class MockDropTargetHandle: WindowDropTargetHandle {
  private var nextListenerId: ListenerId = 0
  private(set) var listeners: [ListenerId: (DropTargetEvent) -> Void] = [:]
  private(set) var removedListenerIds: [ListenerId] = []
  private(set) var isEnabled = true
  private(set) var releaseTemporaryFilesCount = 0
  var failAddListener = false
  var activateOnAdd = true

  var isActive: Bool {
    activateOnAdd && !listeners.isEmpty
  }

  @discardableResult
  func addListener(_ callback: @escaping (DropTargetEvent) -> Void) -> ListenerId {
    guard !failAddListener else { return 0 }
    nextListenerId += 1
    listeners[nextListenerId] = callback
    return nextListenerId
  }

  @discardableResult
  func removeListener(_ listenerId: ListenerId) -> Bool {
    guard listeners.removeValue(forKey: listenerId) != nil else { return false }
    removedListenerIds.append(listenerId)
    return true
  }

  func setEnabled(_ isEnabled: Bool) {
    self.isEnabled = isEnabled
  }

  func releaseTemporaryFiles() {
    releaseTemporaryFilesCount += 1
  }

  func emit(_ event: DropTargetEvent) {
    for callback in listeners.values {
      callback(event)
    }
  }
}

@MainActor
final class FileDropzoneRoutingTests: XCTestCase {
  // MARK: - Payload Classification

  func testCandidatesClassifyFilesFoldersMixedAndSkipUnknownOrInvalid() {
    let kinds: [String: NativeAPI.FilePathKind] = [
      "/tmp/report.pdf": .file,
      "/tmp/assets": .directory,
      "/tmp/missing": .unknown,
      "/tmp/photo.PNG": .file,
    ]
    let candidates = DropFilter.candidates(
      filePaths: ["", "/tmp/report.pdf", "/tmp/missing", "/tmp/assets", "/tmp/photo.PNG"],
      text: "https://example.com/drop",
      pathKind: { kinds[$0] ?? .unknown }
    )
    XCTAssertEqual(
      candidates,
      [
        .file("/tmp/report.pdf"),
        .folder("/tmp/assets"),
        .file("/tmp/photo.PNG"),
        .text("https://example.com/drop"),
      ]
    )

    let filtered = DropFilter.acceptedPayloads(
      candidates,
      accept: .all,
      extensions: ["png"],
      multiple: true
    )
    XCTAssertEqual(
      filtered,
      [
        .folder("/tmp/assets"),
        .file("/tmp/photo.PNG"),
        .url("https://example.com/drop"),
      ]
    )
  }

  func testCandidatesSkipWhitespaceOnlyTextAndRespectSingleSelection() {
    let candidates = DropFilter.candidates(
      filePaths: ["/tmp/folder", "/tmp/a.txt"],
      text: "   \n\t  ",
      pathKind: { $0 == "/tmp/folder" ? .directory : .file }
    )
    XCTAssertEqual(candidates, [.folder("/tmp/folder"), .file("/tmp/a.txt")])

    let single = DropFilter.acceptedPayloads(
      candidates,
      accept: .items,
      extensions: [],
      multiple: false
    )
    XCTAssertEqual(single, [.folder("/tmp/folder")])
  }

  // MARK: - Per-Window Sharing & Lifecycle

  func testPerWindowTargetSharingAndCleanupOnUnregister() {
    var createdTargets: [WindowId: [MockDropTargetHandle]] = [:]
    let router = WindowDropRouter(pathKind: { _ in .file })
    let makeTarget: (WindowId) -> () -> WindowDropTargetHandle? = { windowId in
      {
        let handle = MockDropTargetHandle()
        createdTargets[windowId, default: []].append(handle)
        return handle
      }
    }

    router.upsert(
      id: 1,
      windowId: 10,
      registration: DropZoneRegistration(
        bounds: { NativeAPI.Rectangle(x: 0, y: 0, width: 100, height: 100) },
        accept: .files,
        extensions: [],
        multiple: true,
        enabled: true,
        setTargeted: { _ in },
        onDrop: { _ in }
      ),
      createTarget: makeTarget(10)
    )
    router.upsert(
      id: 2,
      windowId: 10,
      registration: DropZoneRegistration(
        bounds: { NativeAPI.Rectangle(x: 120, y: 0, width: 100, height: 100) },
        accept: .files,
        extensions: [],
        multiple: true,
        enabled: true,
        setTargeted: { _ in },
        onDrop: { _ in }
      ),
      createTarget: makeTarget(10)
    )

    XCTAssertEqual(createdTargets[10]?.count, 1)
    XCTAssertEqual(router.activeWindowCount, 1)
    XCTAssertEqual(router.registrationCount(for: 10), 2)

    router.unregister(id: 1)
    XCTAssertEqual(router.activeWindowCount, 1)
    XCTAssertEqual(createdTargets[10]?.first?.listeners.count, 1)

    router.unregister(id: 2)
    XCTAssertEqual(router.activeWindowCount, 0)
    XCTAssertEqual(createdTargets[10]?.first?.listeners.count, 0)
    XCTAssertEqual(createdTargets[10]?.first?.removedListenerIds.count, 1)
  }

  func testRehostUnregistersOldWindowAndClearsTargetedState() {
    var handles: [WindowId: MockDropTargetHandle] = [:]
    let router = WindowDropRouter(pathKind: { _ in .file })
    var targeted = false

    let makeTarget: (WindowId) -> () -> WindowDropTargetHandle? = { windowId in
      {
        let handle = MockDropTargetHandle()
        handles[windowId] = handle
        return handle
      }
    }

    let reg = DropZoneRegistration(
      bounds: { NativeAPI.Rectangle(x: 10, y: 10, width: 80, height: 80) },
      accept: .files,
      extensions: [],
      multiple: true,
      enabled: true,
      setTargeted: { targeted = $0 },
      onDrop: { _ in }
    )

    router.upsert(id: 1, windowId: 1, registration: reg, createTarget: makeTarget(1))
    handles[1]?.emit(.entered(windowId: 1, position: NativeAPI.Point(x: 20, y: 20)))
    XCTAssertTrue(targeted)

    router.upsert(id: 1, windowId: 2, registration: reg, createTarget: makeTarget(2))
    XCTAssertFalse(targeted)
    XCTAssertEqual(router.registrationCount(for: 1), 0)
    XCTAssertEqual(handles[1]?.listeners.count, 0)
    XCTAssertEqual(router.registrationCount(for: 2), 1)
    XCTAssertEqual(handles[2]?.listeners.count, 1)
  }

  // MARK: - Bounds, Hover, Drop & Cancellation

  func testHoverAndDropInsideBoundsOnlyAndClearOnExitFailureOutside() {
    var handle: MockDropTargetHandle?
    let router = WindowDropRouter(pathKind: { path in
      path.hasSuffix("/") ? .directory : .file
    })
    var targeted = false
    var drops: [[DropPayload]] = []

    router.upsert(
      id: 1,
      windowId: 7,
      registration: DropZoneRegistration(
        bounds: { NativeAPI.Rectangle(x: 20, y: 30, width: 100, height: 50) },
        accept: .all,
        extensions: ["txt"],
        multiple: true,
        enabled: true,
        setTargeted: { targeted = $0 },
        onDrop: { drops.append($0) }
      ),
      createTarget: {
        let created = MockDropTargetHandle()
        handle = created
        return created
      }
    )

    // Validating does not highlight.
    handle?.emit(.validating(windowId: 7, position: NativeAPI.Point(x: 40, y: 40)))
    XCTAssertFalse(targeted)

    // Enter outside bounds does not highlight.
    handle?.emit(.entered(windowId: 7, position: NativeAPI.Point(x: 5, y: 5)))
    XCTAssertFalse(targeted)

    // Move inside bounds highlights.
    handle?.emit(.moved(windowId: 7, position: NativeAPI.Point(x: 50, y: 50)))
    XCTAssertTrue(targeted)

    // Move outside clears highlight.
    handle?.emit(.moved(windowId: 7, position: NativeAPI.Point(x: 200, y: 50)))
    XCTAssertFalse(targeted)

    // Re-enter and exit clears highlight.
    handle?.emit(.moved(windowId: 7, position: NativeAPI.Point(x: 50, y: 50)))
    XCTAssertTrue(targeted)
    handle?.emit(.exited(windowId: 7, position: NativeAPI.Point(x: 50, y: 50)))
    XCTAssertFalse(targeted)

    // Re-enter and fail clears highlight.
    handle?.emit(.entered(windowId: 7, position: NativeAPI.Point(x: 50, y: 50)))
    XCTAssertTrue(targeted)
    handle?.emit(.failed(windowId: 7, position: NativeAPI.Point(x: 50, y: 50), message: "timeout"))
    XCTAssertFalse(targeted)

    // Drop outside bounds delivers nothing.
    handle?.emit(
      .dropped(
        windowId: 7,
        position: NativeAPI.Point(x: 1, y: 1),
        filePaths: ["/tmp/a.txt"],
        text: "hello"
      )
    )
    XCTAssertTrue(drops.isEmpty)

    // Drop inside bounds clears highlight and delivers filtered payload once.
    handle?.emit(.entered(windowId: 7, position: NativeAPI.Point(x: 60, y: 60)))
    XCTAssertTrue(targeted)
    handle?.emit(
      .dropped(
        windowId: 7,
        position: NativeAPI.Point(x: 60, y: 60),
        filePaths: ["/tmp/a.txt", "/tmp/b.png", "/tmp/dir/"],
        text: "note"
      )
    )
    XCTAssertFalse(targeted)
    XCTAssertEqual(drops.count, 1)
    XCTAssertEqual(drops[0], [.file("/tmp/a.txt"), .folder("/tmp/dir/"), .text("note")])
  }

  func testInvalidBoundsAndNonFiniteCoordinatesDoNotMatch() {
    XCTAssertFalse(
      WindowDropRouter.contains(
        NativeAPI.Point(x: .nan, y: 10),
        in: NativeAPI.Rectangle(x: 0, y: 0, width: 100, height: 100)
      )
    )
    XCTAssertFalse(
      WindowDropRouter.contains(
        NativeAPI.Point(x: 10, y: 10),
        in: NativeAPI.Rectangle(x: 0, y: 0, width: 0, height: 100)
      )
    )
    XCTAssertFalse(
      WindowDropRouter.contains(
        NativeAPI.Point(x: 10, y: 10),
        in: NativeAPI.Rectangle(x: 0, y: 0, width: -10, height: 100)
      )
    )
    XCTAssertFalse(
      WindowDropRouter.contains(
        NativeAPI.Point(x: 10, y: 10),
        in: NativeAPI.Rectangle(x: .infinity, y: 0, width: 100, height: 100)
      )
    )
  }

  // MARK: - Overlapping Siblings & Disabled Targets

  func testOverlappingSiblingsRouteDeterministicallyWithoutDuplicates() {
    var handle: MockDropTargetHandle?
    let router = WindowDropRouter(pathKind: { _ in .file })
    var targetedA = false
    var targetedB = false
    var targetedC = false
    var dropsA = 0
    var dropsB = 0
    var dropsC = 0

    let makeTarget: () -> WindowDropTargetHandle? = {
      let created = MockDropTargetHandle()
      handle = created
      return created
    }

    // Large outer zone.
    router.upsert(
      id: 1,
      windowId: 3,
      registration: DropZoneRegistration(
        bounds: { NativeAPI.Rectangle(x: 0, y: 0, width: 200, height: 200) },
        accept: .files,
        extensions: [],
        multiple: true,
        enabled: true,
        setTargeted: { targetedA = $0 },
        onDrop: { _ in dropsA += 1 }
      ),
      createTarget: makeTarget
    )
    // Smaller inner zone.
    router.upsert(
      id: 2,
      windowId: 3,
      registration: DropZoneRegistration(
        bounds: { NativeAPI.Rectangle(x: 20, y: 20, width: 80, height: 80) },
        accept: .files,
        extensions: [],
        multiple: true,
        enabled: true,
        setTargeted: { targetedB = $0 },
        onDrop: { _ in dropsB += 1 }
      ),
      createTarget: makeTarget
    )
    // Equal-size sibling overlapping zone 2, registered later.
    router.upsert(
      id: 3,
      windowId: 3,
      registration: DropZoneRegistration(
        bounds: { NativeAPI.Rectangle(x: 20, y: 20, width: 80, height: 80) },
        accept: .files,
        extensions: [],
        multiple: true,
        enabled: true,
        setTargeted: { targetedC = $0 },
        onDrop: { _ in dropsC += 1 }
      ),
      createTarget: makeTarget
    )

    // Inside all three: smaller area beats outer, later registration (id 3) beats equal-area id 2.
    handle?.emit(.entered(windowId: 3, position: NativeAPI.Point(x: 50, y: 50)))
    XCTAssertFalse(targetedA)
    XCTAssertFalse(targetedB)
    XCTAssertTrue(targetedC)

    handle?.emit(
      .dropped(
        windowId: 3,
        position: NativeAPI.Point(x: 50, y: 50),
        filePaths: ["/tmp/doc.txt"],
        text: nil
      )
    )
    XCTAssertEqual(dropsA, 0)
    XCTAssertEqual(dropsB, 0)
    XCTAssertEqual(dropsC, 1)
    XCTAssertFalse(targetedC)
  }

  func testDisabledTargetIsNotRegisteredAndClearsWhenDisabled() {
    var createdCount = 0
    var handle: MockDropTargetHandle?
    let router = WindowDropRouter(pathKind: { _ in .file })
    var targeted = false
    var dropCount = 0

    let makeTarget: () -> WindowDropTargetHandle? = {
      createdCount += 1
      let created = MockDropTargetHandle()
      handle = created
      return created
    }

    // Initially disabled: no target created.
    router.upsert(
      id: 1,
      windowId: 9,
      registration: DropZoneRegistration(
        bounds: { NativeAPI.Rectangle(x: 0, y: 0, width: 100, height: 100) },
        accept: .files,
        extensions: [],
        multiple: true,
        enabled: false,
        setTargeted: { targeted = $0 },
        onDrop: { _ in dropCount += 1 }
      ),
      createTarget: makeTarget
    )
    XCTAssertEqual(createdCount, 0)
    XCTAssertEqual(router.activeWindowCount, 0)

    // Enable, target, then disable: clears targeted and removes window target.
    router.upsert(
      id: 1,
      windowId: 9,
      registration: DropZoneRegistration(
        bounds: { NativeAPI.Rectangle(x: 0, y: 0, width: 100, height: 100) },
        accept: .files,
        extensions: [],
        multiple: true,
        enabled: true,
        setTargeted: { targeted = $0 },
        onDrop: { _ in dropCount += 1 }
      ),
      createTarget: makeTarget
    )
    XCTAssertEqual(createdCount, 1)
    handle?.emit(.entered(windowId: 9, position: NativeAPI.Point(x: 10, y: 10)))
    XCTAssertTrue(targeted)

    router.upsert(
      id: 1,
      windowId: 9,
      registration: DropZoneRegistration(
        bounds: { NativeAPI.Rectangle(x: 0, y: 0, width: 100, height: 100) },
        accept: .files,
        extensions: [],
        multiple: true,
        enabled: false,
        setTargeted: { targeted = $0 },
        onDrop: { _ in dropCount += 1 }
      ),
      createTarget: makeTarget
    )
    XCTAssertFalse(targeted)
    XCTAssertEqual(router.activeWindowCount, 0)
    XCTAssertEqual(handle?.listeners.count, 0)
    XCTAssertEqual(dropCount, 0)
  }

  // MARK: - Callback Refresh & Deallocation

  func testCallbackOnlyRefreshInvokesLatestOnDropWithoutResync() async {
    var handle: MockDropTargetHandle?
    let router = WindowDropRouter(pathKind: { _ in .file })
    let registration = NativeDropRegistration()
    var targeted = false
    let targetedBinding = Binding<Bool>(
      get: { targeted },
      set: { targeted = $0 }
    )

    var staleCalls = 0
    var latestPayloads: [[DropPayload]] = []
    let dropDelivered = expectation(description: "latest onDrop invoked")

    registration.updateCallbacks(targeted: targetedBinding) { _ in
      staleCalls += 1
    }
    registration.sync(
      windowId: 42,
      bounds: { NativeAPI.Rectangle(x: 0, y: 0, width: 120, height: 80) },
      accept: .files,
      extensions: [],
      multiple: true,
      enabled: true,
      router: router,
      createTarget: {
        let created = MockDropTargetHandle()
        handle = created
        return created
      }
    )

    handle?.emit(.entered(windowId: 42, position: NativeAPI.Point(x: 20, y: 20)))
    XCTAssertTrue(targeted)

    // Refresh only callbacks (simulating parent body re-evaluation without config/window change).
    registration.updateCallbacks(targeted: targetedBinding) { payloads in
      latestPayloads.append(payloads)
      dropDelivered.fulfill()
    }

    handle?.emit(
      .dropped(
        windowId: 42,
        position: NativeAPI.Point(x: 20, y: 20),
        filePaths: ["/tmp/fresh.txt"],
        text: nil
      )
    )

    await fulfillment(of: [dropDelivered], timeout: 2.0)
    XCTAssertFalse(targeted)
    XCTAssertEqual(staleCalls, 0)
    XCTAssertEqual(latestPayloads, [[.file("/tmp/fresh.txt")]])

    registration.unregister()
    XCTAssertEqual(router.activeWindowCount, 0)
  }

  func testRegistrationDeallocatesAndUnregistersWithLiveRouter() async {
    var handle: MockDropTargetHandle?
    let router = WindowDropRouter(pathKind: { _ in .file })
    var targeted = false
    let targetedBinding = Binding<Bool>(
      get: { targeted },
      set: { targeted = $0 }
    )

    weak var weakRegistration: NativeDropRegistration?
    do {
      let registration = NativeDropRegistration()
      weakRegistration = registration

      registration.updateCallbacks(targeted: targetedBinding) { _ in }
      registration.sync(
        windowId: 77,
        bounds: { NativeAPI.Rectangle(x: 0, y: 0, width: 100, height: 100) },
        accept: .files,
        extensions: [],
        multiple: true,
        enabled: true,
        router: router,
        createTarget: {
          let created = MockDropTargetHandle()
          handle = created
          return created
        }
      )

      handle?.emit(.entered(windowId: 77, position: NativeAPI.Point(x: 10, y: 10)))
      XCTAssertTrue(targeted)
      XCTAssertEqual(router.activeWindowCount, 1)
      XCTAssertEqual(router.registrationCount(for: 77), 1)
    }

    // Must deallocate immediately even while the router is alive and holds the registration.
    XCTAssertNil(weakRegistration)

    // Allow deinit's MainActor cleanup task to unregister from the live router.
    await Task.yield()
    await MainActor.run {}

    XCTAssertEqual(router.activeWindowCount, 0)
    XCTAssertEqual(router.registrationCount(for: 77), 0)
    XCTAssertEqual(handle?.listeners.count, 0)
  }

  // MARK: - Registration Failure & Retry

  func testFailedAddListenerZeroIdDoesNotCacheSessionAndRetriesLater() {
    var createdHandles: [MockDropTargetHandle] = []
    let router = WindowDropRouter(pathKind: { _ in .file })
    var drops: [[DropPayload]] = []

    let reg = DropZoneRegistration(
      bounds: { NativeAPI.Rectangle(x: 0, y: 0, width: 100, height: 100) },
      accept: .files,
      extensions: [],
      multiple: true,
      enabled: true,
      setTargeted: { _ in },
      onDrop: { drops.append($0) }
    )

    // First attempt: addListener returns 0.
    router.upsert(id: 1, windowId: 50, registration: reg) {
      let handle = MockDropTargetHandle()
      handle.failAddListener = true
      createdHandles.append(handle)
      return handle
    }

    XCTAssertEqual(createdHandles.count, 1)
    XCTAssertEqual(createdHandles[0].removedListenerIds, [])
    XCTAssertEqual(router.activeWindowCount, 0)
    XCTAssertEqual(router.registrationCount(for: 50), 0)

    // Second attempt: healthy target succeeds and delivers drops.
    router.upsert(id: 1, windowId: 50, registration: reg) {
      let handle = MockDropTargetHandle()
      createdHandles.append(handle)
      return handle
    }

    XCTAssertEqual(createdHandles.count, 2)
    XCTAssertEqual(router.activeWindowCount, 1)
    XCTAssertEqual(router.registrationCount(for: 50), 1)
    createdHandles[1].emit(
      .dropped(
        windowId: 50,
        position: NativeAPI.Point(x: 10, y: 10),
        filePaths: ["/tmp/retried.txt"],
        text: nil
      )
    )
    XCTAssertEqual(drops, [[.file("/tmp/retried.txt")]])
  }

  func testInactiveTargetCleansUpValidListenerAndRetriesLater() {
    var createdHandles: [MockDropTargetHandle] = []
    let router = WindowDropRouter(pathKind: { _ in .file })
    var drops: [[DropPayload]] = []

    let reg = DropZoneRegistration(
      bounds: { NativeAPI.Rectangle(x: 0, y: 0, width: 100, height: 100) },
      accept: .files,
      extensions: [],
      multiple: true,
      enabled: true,
      setTargeted: { _ in },
      onDrop: { drops.append($0) }
    )

    // First attempt: valid listenerId returned, but target.isActive is false.
    router.upsert(id: 1, windowId: 51, registration: reg) {
      let handle = MockDropTargetHandle()
      handle.activateOnAdd = false
      createdHandles.append(handle)
      return handle
    }

    XCTAssertEqual(createdHandles.count, 1)
    XCTAssertEqual(createdHandles[0].removedListenerIds, [1])
    XCTAssertEqual(createdHandles[0].listeners.count, 0)
    XCTAssertEqual(router.activeWindowCount, 0)
    XCTAssertEqual(router.registrationCount(for: 51), 0)

    // Second attempt: target becomes active and registers cleanly.
    router.upsert(id: 1, windowId: 51, registration: reg) {
      let handle = MockDropTargetHandle()
      createdHandles.append(handle)
      return handle
    }

    XCTAssertEqual(createdHandles.count, 2)
    XCTAssertEqual(router.activeWindowCount, 1)
    XCTAssertEqual(router.registrationCount(for: 51), 1)
    createdHandles[1].emit(
      .dropped(
        windowId: 51,
        position: NativeAPI.Point(x: 10, y: 10),
        filePaths: ["/tmp/active.txt"],
        text: nil
      )
    )
    XCTAssertEqual(drops, [[.file("/tmp/active.txt")]])
  }

  #if os(macOS)
    func testMacOSURLClassificationUsesPathKind() {
      let kinds: [String: NativeAPI.FilePathKind] = [
        "/tmp/doc.txt": .file,
        "/tmp/folder": .directory,
        "/tmp/missing": .unknown,
      ]
      let lookup: (String) -> NativeAPI.FilePathKind = { kinds[$0] ?? .unknown }

      XCTAssertEqual(
        DropFilter.candidate(for: URL(fileURLWithPath: "/tmp/doc.txt"), pathKind: lookup),
        .file("/tmp/doc.txt")
      )
      XCTAssertEqual(
        DropFilter.candidate(for: URL(fileURLWithPath: "/tmp/folder"), pathKind: lookup),
        .folder("/tmp/folder")
      )
      XCTAssertNil(
        DropFilter.candidate(for: URL(fileURLWithPath: "/tmp/missing"), pathKind: lookup)
      )
      XCTAssertEqual(
        DropFilter.candidate(for: URL(string: "https://example.com/a")!, pathKind: lookup),
        .url("https://example.com/a")
      )
    }
  #endif
}
