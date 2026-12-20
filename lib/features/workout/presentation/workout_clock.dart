import 'package:material_ui/material_ui.dart';

import '../../../generated/app_localizations.dart';
import 'live_workout_view_model.dart';

enum WorkoutClockMode { workout, setTimer, rest, overdue }

/// Shared by the minimized bar and the app bar shortcut. The session already
/// ticks once a second, even after the rest countdown stops.
class WorkoutClock {
  final WorkoutClockMode mode;
  final Duration duration;

  const WorkoutClock(this.mode, this.duration);

  factory WorkoutClock.fromSession(
    LiveWorkoutViewModel session, {
    DateTime? now,
  }) {
    final id = session.activeSetTimerId;
    if (id != null) {
      return WorkoutClock(
        WorkoutClockMode.setTimer,
        Duration(seconds: session.setTimerElapsedSeconds(id)),
      );
    }
    final end = session.targetRestEndTime;
    if (end == null) {
      return WorkoutClock(WorkoutClockMode.workout, session.elapsedDuration);
    }
    final remaining = end.difference(now ?? DateTime.now());
    if (remaining <= Duration.zero) {
      return WorkoutClock(WorkoutClockMode.overdue, -remaining);
    }
    return WorkoutClock(
      WorkoutClockMode.rest,
      Duration(
        seconds: (remaining.inMicroseconds / Duration.microsecondsPerSecond)
            .ceil(),
      ),
    );
  }

  String get text {
    String two(int value) => value.toString().padLeft(2, '0');
    final prefix = mode == WorkoutClockMode.overdue ? '+' : '';
    final hours = duration.inHours > 0 ? '${two(duration.inHours)}:' : '';
    return '$prefix$hours${two(duration.inMinutes % 60)}:${two(duration.inSeconds % 60)}';
  }

  String label(AppLocalizations l10n) => switch (mode) {
    WorkoutClockMode.workout => l10n.workout,
    WorkoutClockMode.setTimer => l10n.cardioTimeLabel,
    WorkoutClockMode.rest || WorkoutClockMode.overdue => l10n.restTimerLabel,
  };

  Color accent(ColorScheme colors) {
    final dark = colors.brightness == Brightness.dark;
    return switch (mode) {
      WorkoutClockMode.rest =>
        dark ? const Color(0xFFFF9800) : const Color(0xFFAB5100),
      WorkoutClockMode.overdue =>
        dark ? const Color(0xFFFF6B78) : const Color(0xFFC21C36),
      _ => colors.primary,
    };
  }
}
