import AVFoundation
import Flutter
import Foundation

#if canImport(ActivityKit)
  import ActivityKit
#endif

private final class RestAudioPlayerDelegateProxy: NSObject, AVAudioPlayerDelegate {
  var onFinish: (() -> Void)?

  func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
    onFinish?()
  }
}

/// Plays the rest-done chime directly in the background using an active-rest-only
/// `AVAudioSession` (`.playback` + `.mixWithOthers`) so sound playback is
/// decoupled from notification banners and respects the in-app silent-mode toggle.
final class RestBackgroundAudioPlayer {
  private let queue = DispatchQueue(label: "trainlibre.rest_background_audio")
  private let delegateProxy = RestAudioPlayerDelegateProxy()

  private var silentPlayer: AVAudioPlayer?
  private var chimePlayer: AVAudioPlayer?
  private var fireTimer: DispatchSourceTimer?
  private var cleanupWorkItem: DispatchWorkItem?
  private var activeDeadline: Date?
  private var isInterrupted = false
  private var sessionActivatedByUs = false
  private var interruptionObserver: NSObjectProtocol?
  private var darwinObserverRegistered = false

  init() {
    delegateProxy.onFinish = { [weak self] in
      self?.queue.async {
        self?.finishAfterChimeLocked()
      }
    }
  }

  deinit {
    fireTimer?.cancel()
    cleanupWorkItem?.cancel()
    if let observer = interruptionObserver {
      NotificationCenter.default.removeObserver(observer)
    }
    if darwinObserverRegistered {
      let center = CFNotificationCenterGetDarwinNotifyCenter()
      let name = CFNotificationName(
        TrainLibreLiveActivity.restSoundChangedDarwinNotification as CFString
      )
      CFNotificationCenterRemoveObserver(
        center,
        Unmanaged.passUnretained(self).toOpaque(),
        name,
        nil
      )
    }
  }

  var isActive: Bool {
    queue.sync {
      activeDeadline != nil && !isInterrupted
    }
  }

  /// Generates a 1-second silent 16-bit mono PCM WAV buffer at 8 kHz (44-byte
  /// header + 16,000 zero bytes) to keep the background audio session alive
  /// strictly during an active rest countdown.
  static func makeSilentWavData() -> Data {
    let sampleRate: UInt32 = 8_000
    let channels: UInt16 = 1
    let bitsPerSample: UInt16 = 16
    let dataSize: UInt32 = sampleRate * UInt32(channels) * UInt32(bitsPerSample / 8)
    let chunkSize: UInt32 = 36 + dataSize
    let byteRate: UInt32 = sampleRate * UInt32(channels) * UInt32(bitsPerSample / 8)
    let blockAlign: UInt16 = channels * (bitsPerSample / 8)

    var data = Data(capacity: Int(44 + dataSize))
    data.append(contentsOf: "RIFF".utf8)
    appendLE(chunkSize, to: &data)
    data.append(contentsOf: "WAVE".utf8)
    data.append(contentsOf: "fmt ".utf8)
    appendLE(UInt32(16), to: &data)
    appendLE(UInt16(1), to: &data)
    appendLE(channels, to: &data)
    appendLE(sampleRate, to: &data)
    appendLE(byteRate, to: &data)
    appendLE(blockAlign, to: &data)
    appendLE(bitsPerSample, to: &data)
    data.append(contentsOf: "data".utf8)
    appendLE(dataSize, to: &data)
    data.append(Data(count: Int(dataSize)))
    return data
  }

  private static func appendLE<T: FixedWidthInteger>(_ value: T, to data: inout Data) {
    var little = value.littleEndian
    withUnsafeBytes(of: &little) { bytes in
      data.append(contentsOf: bytes)
    }
  }

  @discardableResult
  func schedule(at date: Date, ignoreSilentMode: Bool) -> Bool {
    queue.sync {
      guard ignoreSilentMode, date.timeIntervalSinceNow > 0.5 else {
        stopLocked()
        return false
      }
      if let current = activeDeadline,
         !isInterrupted,
         silentPlayer?.isPlaying == true,
         abs(current.timeIntervalSince(date)) < 0.25 {
        RestSoundScheduler.setBackgroundAudioActiveUntil(date)
        return true
      }
      registerObserversLocked()
      if startAudioLocked(for: date) {
        return true
      }
      stopLocked()
      return false
    }
  }

  func cancel() {
    queue.sync {
      stopLocked()
    }
  }

  private func registerObserversLocked() {
    if interruptionObserver == nil {
      interruptionObserver = NotificationCenter.default.addObserver(
        forName: AVAudioSession.interruptionNotification,
        object: AVAudioSession.sharedInstance(),
        queue: nil
      ) { [weak self] notification in
        self?.queue.async {
          self?.handleInterruptionLocked(notification)
        }
      }
    }
    if !darwinObserverRegistered {
      darwinObserverRegistered = true
      let center = CFNotificationCenterGetDarwinNotifyCenter()
      CFNotificationCenterAddObserver(
        center,
        Unmanaged.passUnretained(self).toOpaque(),
        { _, observer, _, _, _ in
          guard let observer else { return }
          let instance = Unmanaged<RestBackgroundAudioPlayer>
            .fromOpaque(observer)
            .takeUnretainedValue()
          instance.queue.async {
            instance.handleDarwinRestChangeLocked()
          }
        },
        TrainLibreLiveActivity.restSoundChangedDarwinNotification as CFString,
        nil,
        .deliverImmediately
      )
    }
  }

  private func startAudioLocked(for date: Date) -> Bool {
    let interval = date.timeIntervalSinceNow
    guard interval > 0.5 else { return false }

    do {
      let session = AVAudioSession.sharedInstance()
      try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
      try session.setActive(true)
      sessionActivatedByUs = true

      if silentPlayer == nil || silentPlayer?.isPlaying == false {
        let silent = try AVAudioPlayer(
          data: Self.makeSilentWavData(),
          fileTypeHint: AVFileType.wav.rawValue
        )
        silent.numberOfLoops = -1
        silent.volume = 1.0
        silent.prepareToPlay()
        guard silent.play() else { return false }
        silentPlayer = silent
      }

      if chimePlayer == nil {
        guard let url = Bundle.main.url(
          forResource: "timer_done",
          withExtension: "caf"
        ) else {
          return false
        }
        let chime = try AVAudioPlayer(contentsOf: url)
        chime.numberOfLoops = 0
        chime.delegate = delegateProxy
        chime.prepareToPlay()
        chimePlayer = chime
      }

      cleanupWorkItem?.cancel()
      cleanupWorkItem = nil

      armTimerLocked(for: date)
      activeDeadline = date
      isInterrupted = false
      RestSoundScheduler.setBackgroundAudioActiveUntil(date)
      return true
    } catch {
      return false
    }
  }

  private func armTimerLocked(for date: Date) {
    fireTimer?.cancel()
    fireTimer = nil
    let interval = date.timeIntervalSinceNow
    guard interval > 0.5 else { return }
    let timer = DispatchSource.makeTimerSource(queue: queue)
    timer.schedule(wallDeadline: .now() + interval, leeway: .milliseconds(50))
    timer.setEventHandler { [weak self] in
      self?.fireChimeLocked()
    }
    timer.resume()
    fireTimer = timer
  }

  private func fireChimeLocked() {
    fireTimer?.cancel()
    fireTimer = nil
    activeDeadline = nil
    isInterrupted = false
    RestSoundScheduler.setBackgroundAudioActiveUntil(nil)

    guard let chime = chimePlayer else {
      finishAfterChimeLocked()
      return
    }
    chime.currentTime = 0
    guard chime.play() else {
      finishAfterChimeLocked()
      return
    }

    cleanupWorkItem?.cancel()
    let item = DispatchWorkItem { [weak self] in
      self?.finishAfterChimeLocked()
    }
    cleanupWorkItem = item
    queue.asyncAfter(deadline: .now() + 2.5, execute: item)
  }

  private func finishAfterChimeLocked() {
    cleanupWorkItem?.cancel()
    cleanupWorkItem = nil
    // A new rest timer may have started before the chime finished playing.
    guard activeDeadline == nil else { return }
    silentPlayer?.stop()
    silentPlayer = nil
    chimePlayer?.stop()
    chimePlayer = nil
    deactivateSessionIfNeededLocked()
  }

  private func stopLocked() {
    fireTimer?.cancel()
    fireTimer = nil
    cleanupWorkItem?.cancel()
    cleanupWorkItem = nil
    activeDeadline = nil
    isInterrupted = false
    silentPlayer?.stop()
    silentPlayer = nil
    chimePlayer?.stop()
    chimePlayer = nil
    RestSoundScheduler.setBackgroundAudioActiveUntil(nil)
    deactivateSessionIfNeededLocked()
  }

  private func deactivateSessionIfNeededLocked() {
    guard sessionActivatedByUs else { return }
    sessionActivatedByUs = false
    try? AVAudioSession.sharedInstance().setActive(
      false,
      options: .notifyOthersOnDeactivation
    )
  }

  private func handleInterruptionLocked(_ notification: Notification) {
    guard
      let userInfo = notification.userInfo,
      let rawType = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
      let type = AVAudioSession.InterruptionType(rawValue: rawType)
    else { return }

    switch type {
    case .began:
      guard let deadline = activeDeadline, deadline.timeIntervalSinceNow > 0.5 else {
        return
      }
      isInterrupted = true
      fireTimer?.cancel()
      fireTimer = nil
      silentPlayer?.stop()
      silentPlayer = nil
      RestSoundScheduler.setBackgroundAudioActiveUntil(nil)
      RestSoundScheduler.scheduleFromApp(at: deadline, decoupledAudioActive: false)
    case .ended:
      guard isInterrupted else { return }
      let deadline = RestSoundScheduler.storedDeadline() ?? activeDeadline
      guard let deadline,
            deadline.timeIntervalSinceNow > 0.5,
            RestSoundScheduler.ignoreSilentModeEnabled() else {
        stopLocked()
        return
      }
      if startAudioLocked(for: deadline) {
        RestSoundScheduler.scheduleFromApp(at: deadline, decoupledAudioActive: true)
      } else {
        stopLocked()
      }
    @unknown default:
      break
    }
  }

  private func handleDarwinRestChangeLocked() {
    guard
      let deadline = RestSoundScheduler.storedDeadline(),
      RestSoundScheduler.ignoreSilentModeEnabled(),
      deadline.timeIntervalSinceNow > 0.5
    else {
      stopLocked()
      return
    }
    guard activeDeadline != nil else { return }
    if isInterrupted {
      activeDeadline = deadline
      return
    }
    if !startAudioLocked(for: deadline) {
      stopLocked()
      // The extension may have scheduled a silent banner while audio was
      // active. Restore the audible notification if restarting audio fails,
      // unless another intent has already changed or cancelled the timer.
      if RestSoundScheduler.storedDeadline() == deadline,
         deadline.timeIntervalSinceNow > 0.5 {
        RestSoundScheduler.scheduleFromApp(at: deadline, decoupledAudioActive: false)
      }
    }
  }
}

/// MethodChannel between the Flutter app and ActivityKit.
///
/// Everything arriving here is already formatted for display — the Swift side
/// never formats a number, a unit or a localized word.
final class WorkoutLiveActivityBridge {
  static let channelName = "trainlibre.workout/live_activity"

  private var currentActivityId: String?
  private let restAudioPlayer = RestBackgroundAudioPlayer()

  func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "isSupported":
      result(isSupported())
    case "start":
      start(args: call.arguments as? [String: Any], result: result)
    case "update":
      update(args: call.arguments as? [String: Any], result: result)
    case "end":
      end(result: result)
    case "consumePendingCommands":
      result(consumePendingCommands())
    case "scheduleRestSound":
      scheduleRestSound(args: call.arguments as? [String: Any], result: result)
    case "setRestNotificationsEnabled":
      let args = call.arguments as? [String: Any]
      RestSoundScheduler.setNotificationsEnabled(args?["enabled"] as? Bool ?? true, refreshPending: args?["refreshPending"] as? Bool ?? true)
      result(nil)
    case "setRestIgnoreSilentMode":
      let args = call.arguments as? [String: Any]
      let enabled = args?["enabled"] as? Bool ?? true
      if !enabled && restAudioPlayer.isActive {
        restAudioPlayer.cancel()
      }
      RestSoundScheduler.setIgnoreSilentMode(enabled, refreshPending: true)
      result(nil)
    case "cancelRestSound":
      restAudioPlayer.cancel()
      RestSoundScheduler.cancel(notifyDarwin: false)
      result(true)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// Schedules the rest-over sound natively so the Live Activity's intents can
  /// move it when the pause is extended or skipped.
  private func scheduleRestSound(args: [String: Any]?, result: @escaping FlutterResult) {
    guard
      let args,
      let endMs = args["endsAtEpochMs"] as? NSNumber
    else {
      result(false)
      return
    }
    let ignoreSilent = args["ignoreSilentMode"] as? Bool ?? true
    let endDate = Date(timeIntervalSince1970: endMs.doubleValue / 1000)
    RestSoundScheduler.rememberTexts(
      title: args["title"] as? String ?? "",
      body: args["body"] as? String ?? ""
    )
    RestSoundScheduler.setIgnoreSilentMode(ignoreSilent, refreshPending: false)
    let decoupled = restAudioPlayer.schedule(at: endDate, ignoreSilentMode: ignoreSilent)
    RestSoundScheduler.scheduleFromApp(at: endDate, decoupledAudioActive: decoupled)
    result(true)
  }

  private func isSupported() -> Bool {
    #if canImport(ActivityKit)
      if #available(iOS 16.2, *) {
        return ActivityAuthorizationInfo().areActivitiesEnabled
      }
    #endif
    return false
  }

  // MARK: - Lifecycle

  private func start(args: [String: Any]?, result: @escaping FlutterResult) {
    #if canImport(ActivityKit)
      guard #available(iOS 16.2, *) else {
        result(false)
        return
      }
      guard
        ActivityAuthorizationInfo().areActivitiesEnabled,
        let args,
        let attributes = Self.attributes(from: args),
        let unboundedState = Self.contentState(from: args)
      else {
        result(false)
        return
      }
      let state = Self.fittingContentState(unboundedState)

      Task {
        // A workout that was never ended (crash, force quit) would otherwise
        // leave a stale activity behind. This has to complete *before* the new
        // request, or it would tear down the activity we just created.
        await Self.endAll()

        do {
          let activity = try Activity.request(
            attributes: attributes,
            content: ActivityContent(state: state, staleDate: state.restEndsAt),
            pushType: nil
          )
          await MainActor.run {
            self.currentActivityId = activity.id
            result(true)
          }
        } catch {
          await MainActor.run {
            result(FlutterError(
              code: "activity_start_failed",
              message: error.localizedDescription,
              details: nil
            ))
          }
        }
      }
    #else
      result(false)
    #endif
  }

  private func update(args: [String: Any]?, result: @escaping FlutterResult) {
    #if canImport(ActivityKit)
      guard #available(iOS 16.2, *) else {
        result(false)
        return
      }
      guard
        let args,
        let unboundedState = Self.contentState(from: args),
        let activity = Self.activity(withId: currentActivityId)
      else {
        result(false)
        return
      }
      // An intent may already have updated ActivityKit while Flutter still
      // holds the previous state. Wait for the command queue to be applied
      // before accepting an app update that would undo that interaction.
      if let pending = Self.defaults?.array(forKey: TrainLibreLiveActivity.pendingCommandsKey),
         !pending.isEmpty {
        result(true)
        return
      }
      let state = Self.fittingContentState(unboundedState)

      Task {
        // staleDate is what makes the overdue state (S3) appear while the app
        // is suspended — it must be re-armed on every push.
        await activity.update(
          ActivityContent(state: state, staleDate: state.restEndsAt)
        )
        // FlutterResult must be invoked on the platform thread.
        await MainActor.run { result(true) }
      }
    #else
      result(false)
    #endif
  }

  private func end(result: @escaping FlutterResult) {
    #if canImport(ActivityKit)
      guard #available(iOS 16.2, *) else {
        result(false)
        return
      }
      Task {
        await Self.endAll()
        await MainActor.run {
          self.currentActivityId = nil
          Self.defaults?.removeObject(forKey: TrainLibreLiveActivity.pendingCommandsKey)
          Self.defaults?.removeObject(forKey: TrainLibreLiveActivity.restEndsAtKey)
          self.restAudioPlayer.cancel()
          RestSoundScheduler.cancel(notifyDarwin: false)
          result(true)
        }
      }
    #else
      result(false)
    #endif
  }

  #if canImport(ActivityKit)
    @available(iOS 16.2, *)
    private static func activity(withId id: String?) -> Activity<WorkoutActivityAttributes>? {
      let activities = Activity<WorkoutActivityAttributes>.activities
      if let id, let match = activities.first(where: { $0.id == id }) {
        return match
      }
      return activities.first
    }

    @available(iOS 16.2, *)
    private static func endAll() async {
      for activity in Activity<WorkoutActivityAttributes>.activities {
        await activity.end(nil, dismissalPolicy: .immediate)
      }
    }
  #endif

  // MARK: - Pending commands

  private static var defaults: UserDefaults? {
    UserDefaults(suiteName: TrainLibreLiveActivity.appGroupId)
  }

  /// Keep enough room for ActivityKit's envelope around a ContentState. The
  /// UI only needs the first future sets to advance in place, so drop the tail
  /// until the encoded state fits instead of failing to start the activity.
  private static func fittingContentState(
    _ initial: WorkoutActivityAttributes.ContentState
  ) -> WorkoutActivityAttributes.ContentState {
    var state = initial
    while !state.upcomingSets.isEmpty,
          let size = try? JSONEncoder().encode(state).count,
          size > 3_200 {
      state = state.replacingUpcomingSets(Array(state.upcomingSets.dropLast()))
    }
    return state
  }

  /// Returns and clears the commands that Live Activity buttons produced while
  /// the app was not running. The app applies them and is then the single
  /// source of truth again.
  private func consumePendingCommands() -> [[String: Any]] {
    guard let defaults = Self.defaults else { return [] }
    let queue = defaults.array(forKey: TrainLibreLiveActivity.pendingCommandsKey) as? [[String: Any]]
    defaults.removeObject(forKey: TrainLibreLiveActivity.pendingCommandsKey)
    return queue ?? []
  }

  // MARK: - Decoding

  #if canImport(ActivityKit)
    @available(iOS 16.2, *)
    private static func attributes(from args: [String: Any]) -> WorkoutActivityAttributes? {
      guard
        let title = args["workoutTitle"] as? String,
        let startedAt = args["workoutStartedAtEpochMs"] as? NSNumber,
        let deepLink = args["deepLink"] as? String,
        let workoutLogId = args["workoutLogId"] as? NSNumber
      else { return nil }

      return WorkoutActivityAttributes(
        workoutTitle: title,
        workoutStartedAt: Date(timeIntervalSince1970: startedAt.doubleValue / 1000),
        deepLink: deepLink,
        workoutLogId: workoutLogId.intValue,
        labelAddExercise: args["labelAddExercise"] as? String ?? "",
        labelOpenApp: args["labelOpenApp"] as? String ?? "",
        labelSkip: args["labelSkip"] as? String ?? "",
        labelOverdue: args["labelOverdue"] as? String ?? ""
      )
    }

    @available(iOS 16.2, *)
    private static func contentState(
      from args: [String: Any]
    ) -> WorkoutActivityAttributes.ContentState? {
      guard
        let phaseRaw = args["phase"] as? String,
        let phase = WorkoutActivityPhase(rawValue: phaseRaw)
      else { return nil }

      func date(_ key: String) -> Date? {
        guard let ms = args[key] as? NSNumber else { return nil }
        return Date(timeIntervalSince1970: ms.doubleValue / 1000)
      }

      return WorkoutActivityAttributes.ContentState(
        phase: phase,
        restEndsAt: date("restEndsAtEpochMs"),
        restStartedAt: date("restStartedAtEpochMs"),
        setTimerStartedAt: date("setTimerStartedAtEpochMs"),
        setTimerDeadline: date("setTimerDeadlineEpochMs"),
        setTimerTemplateId: (args["setTimerTemplateId"] as? NSNumber)?.intValue,
        setTimerElapsedSeconds: (args["setTimerElapsedSeconds"] as? NSNumber)?.intValue,
        labelStartTimer: args["labelStartTimer"] as? String,
        labelStopTimer: args["labelStopTimer"] as? String,
        labelTimerRunning: args["labelTimerRunning"] as? String,
        exerciseName: args["exerciseName"] as? String ?? "",
        setPosition: args["setPosition"] as? String ?? "",
        badge: WorkoutSetBadge(
          text: args["badgeText"] as? String ?? "",
          colorHex: args["badgeColorHex"] as? String ?? "#8E8E93"
        ),
        metricPrimary: args["metricPrimary"] as? String ?? "",
        metricSecondary: args["metricSecondary"] as? String ?? "",
        metricTertiary: args["metricTertiary"] as? String ?? "",
        metricSeparator: args["metricSeparator"] as? String ?? "×",
        compactPrimary: args["compactPrimary"] as? String ?? "",
        compactSecondary: args["compactSecondary"] as? String ?? "",
        canCompleteSet: args["canCompleteSet"] as? Bool ?? false,
        upcomingSets: (args["upcomingSets"] as? [[String: Any]] ?? [])
          .map(WorkoutActivitySetSnapshot.init(dictionary:))
      )
    }
  #endif
}
