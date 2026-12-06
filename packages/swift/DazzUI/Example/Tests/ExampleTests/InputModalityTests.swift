import DazzUI
import SwiftUI
import XCTest

final class InputModalityTests: XCTestCase {
  func testDetectsOnePlusUbuntuCapacitiveTouchscreenFromProcInputDevices() {
    let onePlusProcDevices = """
      I: Bus=0000 Vendor=0000 Product=0000 Version=0000
      N: Name="pmic_pwrkey"
      B: PROP=0
      B: EV=3

      I: Bus=001c Vendor=0000 Product=0000 Version=0000
      N: Name="NVTCapacitiveTouchScreen"
      P: Phys=input/ts
      H: Handlers=event2
      B: PROP=2
      B: EV=b
      B: ABS=661800000000000
      """
    XCTAssertTrue(TouchDeviceDetection.hasLinuxDirectTouchDevice(in: onePlusProcDevices))
  }

  func testDoesNotDetectMouseOrTouchpadAsDirectTouchscreen() {
    let desktopProcDevices = """
      I: Bus=0003 Vendor=046d Product=c52b Version=0111
      N: Name="Logitech USB Receiver Mouse"
      B: PROP=0
      B: EV=17

      I: Bus=0018 Vendor=06cb Product=cd41 Version=0100
      N: Name="SYNA2B31:00 Touchpad"
      B: PROP=5
      B: EV=b
      """
    // PROP=5 is INPUT_PROP_POINTER (0x1) | INPUT_PROP_BUTTONPAD (0x4), bit 1 (0x2) is unset.
    XCTAssertFalse(TouchDeviceDetection.hasLinuxDirectTouchDevice(in: desktopProcDevices))
  }

  func testEnvironmentInputModalityRoundTrips() {
    var env = EnvironmentValues()
    env.inputModality = .touch
    XCTAssertTrue(env.isTouchDevice)
    XCTAssertEqual(env.inputModality, .touch)

    env.isTouchDevice = false
    XCTAssertFalse(env.isTouchDevice)
    XCTAssertEqual(env.inputModality, .pointer)
  }
}
