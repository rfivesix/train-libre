import SwiftUI
import WidgetKit

// MARK: - Timeline

@available(iOS 18.0, *)
struct RecoveryEntry: TimelineEntry {
  let date: Date
  let recovery: HomeWidgetRecovery?
  var preview = false

  var map: UIImage? {
    if preview { return UIImage(named: "RecoveryPreview") }
    guard let name = recovery?.heatmapImageName,
          let url = TrainLibreHomeWidget.sharedFileURL(named: name) else { return nil }
    return UIImage(contentsOfFile: url.path)
  }
}

@available(iOS 18.0, *)
struct RecoveryProvider: TimelineProvider {
  func placeholder(in context: Context) -> RecoveryEntry {
    RecoveryEntry(date: .now, recovery: .placeholder, preview: true)
  }

  func getSnapshot(in context: Context, completion: @escaping (RecoveryEntry) -> Void) {
    let stored = HomeWidgetSnapshot.load()?.recovery
    if context.isPreview && stored?.heatmapImageName == nil {
      completion(placeholder(in: context))
    } else {
      completion(RecoveryEntry(date: .now, recovery: stored))
    }
  }

  /// Both the counts and the image come from the same app snapshot.
  func getTimeline(in context: Context, completion: @escaping (Timeline<RecoveryEntry>) -> Void) {
    let entry = RecoveryEntry(date: .now, recovery: HomeWidgetSnapshot.load()?.recovery)
    completion(Timeline(entries: [entry], policy: .after(.now.addingTimeInterval(6 * 60 * 60))))
  }
}

// MARK: - Widget

@available(iOS 18.0, *)
struct RecoveryWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(
      kind: TrainLibreHomeWidget.kindRecovery,
      provider: RecoveryProvider()
    ) { entry in
      RecoveryWidgetWrapperView(entry: entry)
        .widgetURL(URL(string: "trainlibre://analytics/recovery"))
    }
    .configurationDisplayName(Text("widget.recovery.name"))
    .description(Text("widget.recovery.description"))
    .supportedFamilies([.systemSmall, .systemMedium, .accessoryInline, .accessoryRectangular])
    .contentMarginsDisabled()
  }
}

// MARK: - View Wrapper

@available(iOS 18.0, *)
struct RecoveryWidgetWrapperView: View {
  let entry: RecoveryEntry

  @Environment(\.widgetFamily) private var family

  var body: some View {
    switch family {
    case .accessoryInline:
      RecoveryLockScreenInline(recovery: entry.recovery)
        .containerBackground(.clear, for: .widget)
    case .accessoryRectangular:
      RecoveryLockScreenRectangular(recovery: entry.recovery)
        .containerBackground(.clear, for: .widget)
    default:
      RecoveryWidgetView(recovery: entry.recovery, map: entry.map, small: family == .systemSmall)
        .statsWidgetContainer(inset: family == .systemSmall ? 6 : StatsTheme.padding)
    }
  }
}

// MARK: - Lock Screen Views

@available(iOS 18.0, *)
struct RecoveryLockScreenInline: View {
  let recovery: HomeWidgetRecovery?

  private func count(for stateKey: String) -> Int {
    guard let recovery else { return 0 }
    return recovery.states.first(where: { $0.state == stateKey })?.count ?? 0
  }

  var body: some View {
    let ready = count(for: "ready")
    let recovering = count(for: "recovering")
    let fresh = count(for: "fresh")
    let readyLabel = String(localized: "widget.recovery.state.ready.short")
    let recoveringLabel = String(localized: "widget.recovery.state.recovering.short")
    let freshLabel = String(localized: "widget.recovery.state.fresh.short")
    Text("\(ready) \(readyLabel) · \(recovering) \(recoveringLabel) · \(fresh) \(freshLabel)")
  }
}

@available(iOS 18.0, *)
struct RecoveryLockScreenRectangular: View {
  let recovery: HomeWidgetRecovery?

  private func count(for stateKey: String) -> Int {
    guard let recovery else { return 0 }
    return recovery.states.first(where: { $0.state == stateKey })?.count ?? 0
  }

  var body: some View {
    let ready = count(for: "ready")
    let recovering = count(for: "recovering")
    let fresh = count(for: "fresh")

    VStack(alignment: .leading, spacing: 3) {
      stateRow(count: ready, label: String(localized: "widget.recovery.state.ready"))
      stateRow(count: recovering, label: String(localized: "widget.recovery.state.recovering"))
      stateRow(count: fresh, label: String(localized: "widget.recovery.state.fresh"))
    }
  }

  private func stateRow(count: Int, label: String) -> some View {
    HStack(spacing: 6) {
      Text("\(count)")
        .font(.system(size: 13, weight: .bold, design: .monospaced))
        .frame(width: 18, alignment: .trailing)
      Text(label)
        .font(.system(size: 12, weight: .medium))
        .lineLimit(1)
    }
  }
}

// MARK: - View

@available(iOS 18.0, *)
struct RecoveryWidgetView: View {
  let recovery: HomeWidgetRecovery?
  let map: UIImage?
  let small: Bool

  @Environment(\.colorScheme) private var colorScheme
  @Environment(\.widgetRenderingMode) private var renderingMode

  private var palette: StatsPalette {
    StatsPalette(colorScheme: colorScheme, renderingMode: renderingMode)
  }

  var body: some View {
    if let recovery, recovery.hasData, !recovery.states.isEmpty {
      if small, let map {
        bodyMap(map)
          .accessibilityLabel(Text(recovery.states.map { "\($0.count) \($0.label)" }.joined(separator: ", ")))
      } else {
        GeometryReader { geo in
          HStack(spacing: StatsTheme.rowSpacing) {
            VStack(alignment: .leading, spacing: 9) {
              if !small {
                StatsHeader(title: Text("widget.recovery.name"), palette: palette)
              }
              VStack(spacing: 5) {
                ForEach(Array(recovery.states.enumerated()), id: \.offset) { index, state in
                  RecoveryPill(
                    state: state, palette: palette,
                    emphasis: emphasis(forIndex: index, of: recovery.states.count)
                  )
                }
              }
            }
            .frame(width: map == nil ? geo.size.width : geo.size.width * 0.55)
            if let map {
              bodyMap(map).accessibilityHidden(true)
            }
          }
        }
      }
    } else if small {
      Text("widget.recovery.empty.body")
        .font(.system(size: 13, weight: .medium))
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    } else {
      VStack(alignment: .leading, spacing: StatsTheme.rowSpacing) {
        StatsHeader(title: Text("widget.recovery.name"), palette: palette)
        emptyBody
      }
    }
  }

  private func bodyMap(_ map: UIImage) -> some View {
    Image(uiImage: map)
      .resizable()
      .widgetAccentedRenderingMode(.fullColor)
      .scaledToFit()
      .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  private func emphasis(forIndex index: Int, of count: Int) -> Double {
    guard count > 1 else { return 1 }
    return 1 - Double(index) / Double(count - 1)
  }

  /// No workout has been logged yet, so there is nothing to recover from.
  private var emptyBody: some View {
    VStack(alignment: .leading, spacing: 9) {
      Text("widget.recovery.empty.body")
        .font(.system(size: 12))
        .foregroundStyle(palette.secondaryText)
        .lineLimit(2)
        .fixedSize(horizontal: false, vertical: true)

      StatsActionPill(
        label: Text("widget.startWorkout"),
        destination: URL(string: "trainlibre://action/start_workout")!,
        palette: palette
      )
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    .padding(12)
    .background(palette.secondarySurface, in: RoundedRectangle(cornerRadius: StatsTheme.pillRadius, style: .continuous))
    .overlay(
      RoundedRectangle(cornerRadius: StatsTheme.pillRadius, style: .continuous)
        .stroke(Color.primary.opacity(0.07), lineWidth: 1)
    )
  }
}

/// A fixed count column keeps all three labels aligned.
@available(iOS 18.0, *)
struct RecoveryPill: View {
  let state: HomeWidgetRecoveryState
  let palette: StatsPalette
  let emphasis: Double

  var body: some View {
    HStack(spacing: 9) {
      Text("\(state.count)")
        .font(StatsTheme.headlineFont.monospacedDigit())
        .foregroundStyle(palette.stateColor(state.colorHex))
        .lineLimit(1)
        .minimumScaleFactor(0.75)
        .frame(width: 23)
      Text(state.label)
        .font(.system(size: 14, weight: .medium))
        .foregroundStyle(palette.onSurface)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }
    .padding(.horizontal, 10)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    .background(palette.secondarySurface, in: RoundedRectangle(cornerRadius: 11, style: .continuous))
    .overlay(
      RoundedRectangle(cornerRadius: 11, style: .continuous)
        .stroke(
          palette.stateBorder(state.colorHex, emphasis: emphasis),
          lineWidth: palette.stateBorderWidth(emphasis: emphasis)
        )
    )
  }
}

// MARK: - Gallery placeholder

@available(iOS 18.0, *)
extension HomeWidgetRecovery {
  /// Gallery data matches the bundled RecoveryPreview image.
  static var placeholder: HomeWidgetRecovery {
    HomeWidgetRecovery(
      hasData: true,
      states: [
        HomeWidgetRecoveryState(
          state: "recovering",
          label: String(localized: "widget.recovery.state.recovering"),
          count: 11, percent: 85, colorHex: "#FF9800"
        ),
        HomeWidgetRecoveryState(
          state: "ready",
          label: String(localized: "widget.recovery.state.ready"),
          count: 1, percent: 8, colorHex: "#2196F3"
        ),
        HomeWidgetRecoveryState(
          state: "fresh",
          label: String(localized: "widget.recovery.state.fresh"),
          count: 1, percent: 8, colorHex: "#4CAF50"
        ),
      ]
    )
  }
}
