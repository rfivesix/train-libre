import Foundation
import UserNotifications

/// Schedules the "rest is over" alert natively, so that both the app and the
/// Live Activity's App Intents can reschedule or cancel it.
///
/// Why not `flutter_local_notifications`: `AdjustRestIntent` and
/// `SkipRestIntent` run in the widget extension's process, which has no Flutter
/// engine. Without a native scheduler they can move the rest end date while
/// the app is suspended and leave the notification behind on the old time —
/// so `+15s` would beep 15 seconds early and `Skip` would beep at all.
///
/// When the main app keeps a decoupled background audio session active for the
/// rest countdown, audio playback is handled directly via `AVAudioPlayer`
/// instead of `UNNotificationContent.sound`, so the notification banner can be
/// silent (`bannerOnly`) or omitted completely (`none`) depending on the user's
/// notification toggle.
public enum RestSoundScheduler {
  public static let requestIdentifier = "trainlibre.rest_timer_done"

  public enum RestNotificationPlan: Equatable {
    case none
    case bannerOnly
    case withSound(showAlert: Bool)
  }

  private static let titleKey = "rest_sound_title"
  private static let bodyKey = "rest_sound_body"
  private static let enabledKey = "rest_sound_notifications_enabled"
  private static let ignoreSilentModeKey = "rest_sound_ignore_silent_mode"
  private static let deadlineEpochKey = "rest_sound_deadline_epoch"
  private static let backgroundAudioUntilKey = "rest_sound_bg_audio_until"
  private static let revisionKey = "rest_sound_revision"

  private static var defaults: UserDefaults? {
    UserDefaults(suiteName: TrainLibreLiveActivity.appGroupId)
  }

  public static func notificationPlan(
    showAlert: Bool,
    decoupledAudioActive: Bool
  ) -> RestNotificationPlan {
    if decoupledAudioActive {
      return showAlert ? .bannerOnly : .none
    }
    return .withSound(showAlert: showAlert)
  }

  /// Remembers the localized text so the intents can reschedule without
  /// knowing anything about the app's string catalog.
  public static func rememberTexts(title: String, body: String) {
    defaults?.set(title, forKey: titleKey)
    defaults?.set(body, forKey: bodyKey)
  }

  public static func ignoreSilentModeEnabled() -> Bool {
    defaults?.object(forKey: ignoreSilentModeKey) as? Bool != false
  }

  public static func notificationsEnabled() -> Bool {
    defaults?.object(forKey: enabledKey) as? Bool != false
  }

  public static func storedDeadline() -> Date? {
    guard let epoch = defaults?.object(forKey: deadlineEpochKey) as? Double,
          epoch > 0 else { return nil }
    return Date(timeIntervalSince1970: epoch)
  }

  public static func setBackgroundAudioActiveUntil(_ date: Date?) {
    if let date {
      defaults?.set(date.timeIntervalSince1970, forKey: backgroundAudioUntilKey)
    } else {
      defaults?.removeObject(forKey: backgroundAudioUntilKey)
    }
  }

  public static func isBackgroundAudioActive(
    until: Date?,
    now: Date = Date()
  ) -> Bool {
    guard let until else { return false }
    return until.timeIntervalSince(now) > 0.5
  }

  public static func isBackgroundAudioActive(now: Date = Date()) -> Bool {
    guard let epoch = defaults?.object(forKey: backgroundAudioUntilKey) as? Double,
          epoch > 0 else { return false }
    return isBackgroundAudioActive(
      until: Date(timeIntervalSince1970: epoch),
      now: now
    )
  }

  public static func postDarwinNotification() {
    let center = CFNotificationCenterGetDarwinNotifyCenter()
    let name = CFNotificationName(
      TrainLibreLiveActivity.restSoundChangedDarwinNotification as CFString
    )
    CFNotificationCenterPostNotification(center, name, nil, nil, true)
  }

  public static func setIgnoreSilentMode(
    _ enabled: Bool,
    refreshPending: Bool = true
  ) {
    defaults?.set(enabled, forKey: ignoreSilentModeKey)
    guard refreshPending else { return }
    guard let date = storedDeadline(), date.timeIntervalSinceNow > 0.5 else {
      return
    }
    scheduleNotification(
      at: date,
      decoupledAudioActive: enabled && isBackgroundAudioActive()
    )
  }

  public static func setNotificationsEnabled(
    _ enabled: Bool,
    refreshPending: Bool = true
  ) {
    defaults?.set(enabled, forKey: enabledKey)
    guard refreshPending else { return }
    if let date = storedDeadline(), date.timeIntervalSinceNow > 0.5 {
      scheduleNotification(
        at: date,
        decoupledAudioActive: isBackgroundAudioActive() && ignoreSilentModeEnabled()
      )
      return
    }
    let revision = defaults?.integer(forKey: revisionKey) ?? 0
    UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
      guard (defaults?.integer(forKey: revisionKey) ?? 0) == revision,
            let request = requests.first(where: { $0.identifier == requestIdentifier }),
            let trigger = request.trigger as? UNTimeIntervalNotificationTrigger,
            let date = trigger.nextTriggerDate() else { return }
      schedule(at: date)
    }
  }

  /// Schedules the notification counterpart when the main app is in charge of
  /// background audio (or has already fallen back to notification-based sound).
  public static func scheduleFromApp(at date: Date, decoupledAudioActive: Bool) {
    defaults?.set((defaults?.integer(forKey: revisionKey) ?? 0) + 1, forKey: revisionKey)
    let center = UNUserNotificationCenter.current()
    center.removePendingNotificationRequests(withIdentifiers: [requestIdentifier])
    center.removeDeliveredNotifications(withIdentifiers: [requestIdentifier])

    guard date.timeIntervalSinceNow > 0.5 else {
      defaults?.removeObject(forKey: deadlineEpochKey)
      setBackgroundAudioActiveUntil(nil)
      return
    }

    defaults?.set(date.timeIntervalSince1970, forKey: deadlineEpochKey)
    setBackgroundAudioActiveUntil(decoupledAudioActive ? date : nil)
    scheduleNotification(at: date, decoupledAudioActive: decoupledAudioActive)
  }

  /// Called by Live Activity App Intents in the widget extension process when
  /// the rest timer is adjusted while the app may be suspended or awake in
  /// background audio mode.
  public static func schedule(at date: Date) {
    defaults?.set((defaults?.integer(forKey: revisionKey) ?? 0) + 1, forKey: revisionKey)
    let center = UNUserNotificationCenter.current()
    center.removePendingNotificationRequests(withIdentifiers: [requestIdentifier])
    center.removeDeliveredNotifications(withIdentifiers: [requestIdentifier])

    guard date.timeIntervalSinceNow > 0.5 else {
      defaults?.removeObject(forKey: deadlineEpochKey)
      setBackgroundAudioActiveUntil(nil)
      postDarwinNotification()
      return
    }

    let decoupledActive = isBackgroundAudioActive(now: Date()) && ignoreSilentModeEnabled()
    defaults?.set(date.timeIntervalSince1970, forKey: deadlineEpochKey)
    if decoupledActive {
      setBackgroundAudioActiveUntil(date)
    }
    scheduleNotification(at: date, decoupledAudioActive: decoupledActive)
    postDarwinNotification()
  }

  private static func scheduleNotification(
    at date: Date,
    decoupledAudioActive: Bool
  ) {
    let center = UNUserNotificationCenter.current()
    center.removePendingNotificationRequests(withIdentifiers: [requestIdentifier])
    center.removeDeliveredNotifications(withIdentifiers: [requestIdentifier])

    let interval = date.timeIntervalSinceNow
    // Anything already due is pointless to schedule — the moment has passed.
    guard interval > 0.5 else { return }

    let plan = notificationPlan(
      showAlert: notificationsEnabled(),
      decoupledAudioActive: decoupledAudioActive
    )

    let content = UNMutableNotificationContent()
    switch plan {
    case .none:
      return
    case .bannerOnly:
      content.title = defaults?.string(forKey: titleKey) ?? ""
      content.body = defaults?.string(forKey: bodyKey) ?? ""
      content.sound = nil
    case .withSound(let showAlert):
      if showAlert {
        content.title = defaults?.string(forKey: titleKey) ?? ""
        content.body = defaults?.string(forKey: bodyKey) ?? ""
      }
      // Custom notification sounds must be present in the app bundle root and
      // use a supported short format. Convert the actual Flutter timer_done.mp3
      // to CAF; a Flutter asset path is not visible to UserNotifications.
      content.sound = UNNotificationSound(
        named: UNNotificationSoundName(rawValue: "timer_done.caf")
      )
    }

    // The Runner target still deploys to iOS 16.2; interruptionLevel is 15+.
    if #available(iOS 15.0, *) {
      // Time-sensitive so the alert still lands while a Focus mode is on —
      // being late for the next set is exactly what this is for.
      content.interruptionLevel = .timeSensitive
    }

    let request = UNNotificationRequest(
      identifier: requestIdentifier,
      content: content,
      trigger: UNTimeIntervalNotificationTrigger(
        timeInterval: interval,
        repeats: false
      )
    )
    center.add(request)
  }

  public static func cancel(notifyDarwin: Bool = true) {
    defaults?.set((defaults?.integer(forKey: revisionKey) ?? 0) + 1, forKey: revisionKey)
    defaults?.removeObject(forKey: deadlineEpochKey)
    if !notifyDarwin {
      setBackgroundAudioActiveUntil(nil)
    }
    let center = UNUserNotificationCenter.current()
    center.removePendingNotificationRequests(withIdentifiers: [requestIdentifier])
    center.removeDeliveredNotifications(withIdentifiers: [requestIdentifier])
    if notifyDarwin {
      postDarwinNotification()
    }
  }
}
