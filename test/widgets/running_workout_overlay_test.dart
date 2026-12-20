import 'package:train_libre/features/workout/presentation/workout_clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/features/app/presentation/widgets/running_workout_overlay.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/util/design_constants.dart';

Widget _host({
  bool isResting = false,
  String? exerciseName = 'Lat Pulldown (Cable)',
  VoidCallback? onExpand,
  VoidCallback? onDiscard,
}) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: Scaffold(
      body: Center(
        child: RunningWorkoutOverlay(
          clock: isResting
              ? const WorkoutClock(
                  WorkoutClockMode.rest,
                  Duration(minutes: 1, seconds: 53),
                )
              : const WorkoutClock(
                  WorkoutClockMode.workout,
                  Duration(minutes: 5, seconds: 23),
                ),
          exerciseName: exerciseName,
          onExpand: onExpand ?? () {},
          onDiscard: onDiscard ?? () {},
        ),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'shows the workout duration and the next exercise while running',
    (tester) async {
      await tester.pumpWidget(_host());
      await tester.pumpAndSettle();

      expect(find.textContaining('Workout'), findsOneWidget);
      expect(find.textContaining('05:23'), findsOneWidget);
      expect(find.text('Lat Pulldown (Cable)'), findsOneWidget);
      expect(find.byIcon(LucideIcons.chevron_up), findsOneWidget);
      expect(find.byIcon(LucideIcons.trash), findsOneWidget);
    },
  );

  testWidgets('switches to the rest countdown while a pause runs', (
    tester,
  ) async {
    await tester.pumpWidget(_host(isResting: true));
    await tester.pumpAndSettle();

    expect(find.textContaining('Rest'), findsOneWidget);
    expect(find.textContaining('01:53'), findsOneWidget);
    expect(find.textContaining('05:23'), findsNothing);
  });

  testWidgets('leaves the second row out when no exercise is in the workout', (
    tester,
  ) async {
    await tester.pumpWidget(_host(exerciseName: null));
    await tester.pumpAndSettle();

    expect(find.textContaining('Workout'), findsOneWidget);
    // No placeholder copy — the row is simply absent.
    expect(find.byType(Text), findsOneWidget);
  });

  testWidgets('the affordances match the bottom navigation pill geometry', (
    tester,
  ) async {
    await tester.pumpWidget(_host());
    await tester.pumpAndSettle();

    final bar = tester.getRect(find.byType(RunningWorkoutOverlay));
    for (final icon in [LucideIcons.chevron_up, LucideIcons.trash]) {
      final circle = tester.getRect(
        find
            .ancestor(of: find.byIcon(icon), matching: find.byType(SizedBox))
            .first,
      );
      expect(circle.height, DesignConstants.floatingBarPillSize);
      expect(circle.width, DesignConstants.floatingBarPillSize);
      // Same inset from the bar's edge as the selected-tab indicator.
      expect(circle.top - bar.top, DesignConstants.floatingBarPillInset);
      expect(bar.bottom - circle.bottom, DesignConstants.floatingBarPillInset);
    }
  });

  testWidgets('tapping the bar expands, tapping the bin discards', (
    tester,
  ) async {
    var expanded = 0;
    var discarded = 0;
    await tester.pumpWidget(
      _host(onExpand: () => expanded++, onDiscard: () => discarded++),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lat Pulldown (Cable)'));
    await tester.pump();
    expect(expanded, 1);
    expect(discarded, 0);

    await tester.tap(find.byIcon(LucideIcons.trash));
    await tester.pump();
    expect(discarded, 1);
    // The discard button must not double as the expand target.
    expect(expanded, 1);
  });
}
