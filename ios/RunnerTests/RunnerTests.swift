import AVFoundation
import Flutter
import UIKit
import XCTest

@testable import Runner

class RunnerTests: XCTestCase {

  func testNotificationPlanDecoupledWithBannerEnabledIsBannerOnly() {
    XCTAssertEqual(
      RestSoundScheduler.notificationPlan(
        showAlert: true,
        decoupledAudioActive: true
      ),
      .bannerOnly
    )
  }

  func testNotificationPlanDecoupledWithBannerDisabledIsNone() {
    XCTAssertEqual(
      RestSoundScheduler.notificationPlan(
        showAlert: false,
        decoupledAudioActive: true
      ),
      .none
    )
  }

  func testNotificationPlanFallbackIncludesSound() {
    XCTAssertEqual(
      RestSoundScheduler.notificationPlan(
        showAlert: true,
        decoupledAudioActive: false
      ),
      .withSound(showAlert: true)
    )
    XCTAssertEqual(
      RestSoundScheduler.notificationPlan(
        showAlert: false,
        decoupledAudioActive: false
      ),
      .withSound(showAlert: false)
    )
  }

  func testBackgroundAudioActiveChecksFutureThreshold() {
    let now = Date(timeIntervalSince1970: 1_000)
    XCTAssertFalse(
      RestSoundScheduler.isBackgroundAudioActive(until: nil, now: now)
    )
    XCTAssertFalse(
      RestSoundScheduler.isBackgroundAudioActive(
        until: now.addingTimeInterval(-1),
        now: now
      )
    )
    XCTAssertFalse(
      RestSoundScheduler.isBackgroundAudioActive(
        until: now.addingTimeInterval(0.5),
        now: now
      )
    )
    XCTAssertTrue(
      RestSoundScheduler.isBackgroundAudioActive(
        until: now.addingTimeInterval(0.6),
        now: now
      )
    )
  }

  func testMakeSilentWavDataProducesValidSilentPcmForAVAudioPlayer() throws {
    let data = RestBackgroundAudioPlayer.makeSilentWavData()
    XCTAssertEqual(data.count, 16_044)
    XCTAssertEqual(String(data: data.prefix(4), encoding: .ascii), "RIFF")
    XCTAssertEqual(
      String(data: data.subdata(in: 8..<12), encoding: .ascii),
      "WAVE"
    )
    XCTAssertTrue(data.dropFirst(44).allSatisfy { $0 == 0 })

    let player = try AVAudioPlayer(
      data: data,
      fileTypeHint: AVFileType.wav.rawValue
    )
    XCTAssertEqual(player.duration, 1.0, accuracy: 0.01)
  }

  func testAppIconBridgeValidatesAllowedAlternateNames() {
    XCTAssertEqual(AppIconBridge.allowedAlternateIconNames.count, 9)
    XCTAssertTrue(AppIconBridge.isValidIconName(nil))
    for name in [
      "trainlibre_blue",
      "trainlibre_gold",
      "trainlibre_gray",
      "trainlibre_orange",
      "trainlibre_purple",
      "trainlibre_red",
      "trainlibre_rose",
      "trainlibre_teal",
      "trainlibre_white",
    ] {
      XCTAssertTrue(AppIconBridge.isValidIconName(name))
    }
    XCTAssertFalse(AppIconBridge.isValidIconName(""))
    XCTAssertFalse(AppIconBridge.isValidIconName("trainlibre_icon_v2"))
    XCTAssertFalse(AppIconBridge.isValidIconName("trainlibre_unknown"))
  }

  func testAppIconBridgeDetectsIdempotentIconSelection() {
    XCTAssertTrue(AppIconBridge.shouldSkipChange(current: nil, requested: nil))
    XCTAssertTrue(
      AppIconBridge.shouldSkipChange(
        current: "trainlibre_blue",
        requested: "trainlibre_blue"
      )
    )
    XCTAssertFalse(
      AppIconBridge.shouldSkipChange(current: nil, requested: "trainlibre_blue")
    )
    XCTAssertFalse(
      AppIconBridge.shouldSkipChange(
        current: "trainlibre_blue",
        requested: "trainlibre_red"
      )
    )
  }
}
