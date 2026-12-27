# Data flow and state lifecycle

Many database-backed screens use reactive repository streams for reads and repository methods for commands. This is a common pattern, not a rule that every feature must use streams: some operations intentionally read a one-time snapshot, call a platform API, or use local widget state. Follow the feature's repository and view model implementation.

```text
screen action → view model/use case → repository → data source / platform
      ↑                                      │
      └── state update ← watched query ← committed database change
```

## Reads and writes

Drift query watches rerun when relevant database tables change. Repository watch methods expose those results to consumers; view models map them into presentation state and notify listeners. For a concrete example, follow diary watch methods from their repository/data source to the screen's view model.

Writes are asynchronous commands through repository APIs. A command may return an identifier, status, or computed result, so do not assume every write is `void` or that all resulting UI state arrives via a stream. A database watch is useful when multiple screens or services can change the same records; a local form may instead retain draft state until save.

## Wellbeing entries

`WellbeingRepository` stores events in `wellbeing_entries` (schema 51) and exposes all, selected-day and ongoing-entry watches. `kind` distinguishes complaints, bowel movements and ratings; optional symptom, severity, value, status, note and bowel fields hold category-specific data. Sleep quality is limited to one non-deleted entry per local wake-up day by repository writes.

`occurred_at` stores an instant for exact or approximate times. Day and day-part starts use local midnight plus `time_precision` and, for day parts, `day_part`; a day-part end uses a representative hour with `end_precision`. Compare imprecise times as ranges rather than treating those placeholders as exact. Night is conservatively treated as the whole named day. `duration_minutes` is used when an ended complaint has a duration instead of an end time. The diary and history use local calendar days. Full backups include the table; restoring an older backup without it produces an empty wellbeing diary.

Editing and deleting use the entry's `updated_at` and status as an optimistic concurrency token. Drift stores timestamps at second precision, so each update, finish and undo advances the token by at least one second, even for rapid successive operations. A finish returns its revision to the undo action, which can only undo that exact finish if no later edit has occurred. The token can therefore be ahead of wall-clock time and must not be interpreted as the event time.

## Diary reminders and local reset

`DiaryReminderService` watches writes to nutrition, fluid, macro, measurement, goal, settings and product tables. It coalesces changes for 200 ms, then recomputes upcoming alarms from diary snapshots. `DiaryReminderPlan` uses local clock times and skips past slots and quiet hours. The service schedules up to 22 alarms over seven days. [Diary reminder settings](../user_guide/notifications.md#set-diary-reminders-and-quiet-hours) describes the conditions.

`LocalAppDataResetService` waits for reminder and widget work to stop before clearing local state. It forgets the local telemetry identity, waits for pending iCloud work, clears preferences, cancels notifications and removes user records, credentials, personal media and temporary exports. Files already saved to a backup or export destination remain there.

## Subscription and widget lifetimes

The owner of a `StreamSubscription` must cancel it when its inputs change or its owner is disposed. When replacing a date- or filter-scoped query, guard against late events from the previous query; cancellation is asynchronous for `StreamSubscription.cancel()`, so the exact sequence and any generation guards should match the implementation. On disposal, cancel owned subscriptions and dispose owned notifiers/controllers. Do not dispose dependencies merely borrowed from Provider.

Provider ownership matters: `ChangeNotifierProvider(create: ...)` owns and disposes the created notifier; `.value` exposes an existing object whose owner is elsewhere. `HomeWidgetSyncService`, for example, is created by the root provider and its registered provider disposer calls `dispose()`.

## Async UI work

Use explicit loading/error/result state for operations that outlive a synchronous frame. A boolean guard can prevent duplicate submissions when the UI disables a control while work is active, but it is not itself cancellation and does not prevent stale results from replacing newer input. Search screens should invalidate or identify requests when queries change; cancellation support depends on the underlying operation.

When implementing an async callback, consider: whether the widget/view model may have been disposed before completion; whether a newer request supersedes it; whether errors reach user-visible state; and whether platform calls can be interrupted. Check `mounted` before widget context/state updates after an await, and use a request generation/token when ordering matters.

## Startup prompts and iOS ratings

On cold start, `MainScreen._runStartupPrompts` handles consent after restore, the tour, release announcements, the AI introduction, the roadmap invitation and the telemetry follow-up before scheduling a rating request. A return from the background uses the resume path. A transient inactive state alone does not count as a new opening.

`LiveWorkoutViewModel` and `DiaryLocalDataSource` call `AppReviewService.record` after saving an activity. The first pending trigger and timestamp are stored in `store_review_pending_activity`. The service checks that the activity predates the opening. After four seconds the main tab must still be current and available. A successful native call clears the pending activity and records the opening time in `store_review_last_request_ms`. Another request requires a new activity and 30 elapsed days. A failed call keeps the activity for a later opening.

The `trainlibre.app/review` channel returns whether the app called StoreKit. Apple provides no callback for display or submission. [Apple’s testing guidance](https://developer.apple.com/documentation/storekit/skstorereviewcontroller/requestreview%28in%3A%29) explains why TestFlight suppresses the prompt. Use a development build for UI checks and `test/services/app_review_service_test.dart` for scheduling tests. See [feedback and privacy settings](../user_guide/settings_and_privacy.md) for the separate roadmap survey and diagnostic reports.

## Where to trace behavior

- Feature-specific repositories and data sources: `lib/features/*/data/`.
- View models and screens: `lib/features/*/application/` and `presentation/` (some features use different names/layouts).
- Shared database/watch implementation: `lib/data/drift_database.dart` and `lib/core/infrastructure/`.
- Root dependency ownership: `lib/main.dart`.

The [Home-screen Widgets guide](ios_home_screen_widgets.md) describes the separate snapshot publication path. Product rules belong in [Feature Documentation](../features/overview.md).
