import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/features/exercise_catalog/presentation/exercise_catalog_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:train_libre/features/workout/domain/models/workout_log.dart';
import 'package:train_libre/features/workout/presentation/live_workout_screen.dart';
import 'package:train_libre/features/workout/presentation/live_workout_view_model.dart';
import 'package:train_libre/features/workout/presentation/workout_clock.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/widgets/common/card_morph_route.dart';
import 'package:train_libre/widgets/common/global_app_bar.dart';

class _Session extends ChangeNotifier implements LiveWorkoutViewModel {
  @override
  bool isActive = true;
  @override
  final workoutLog = WorkoutLog(startTime: DateTime(2026));
  @override
  int? activeSetTimerId;
  @override
  int setTimerElapsedSeconds(int templateId) => 77;
  @override
  DateTime? targetRestEndTime;
  @override
  Duration get elapsedDuration => const Duration(hours: 1, seconds: 9);
  void tick() => notifyListeners();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Observer extends NavigatorObserver {
  Route<dynamic>? last;
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    last = route;
  }
}

Widget _host(_Session session, _Observer observer, {bool show = true}) {
  return ChangeNotifierProvider<LiveWorkoutViewModel>.value(
    value: session,
    child: MaterialApp(
      theme: ThemeData.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      navigatorObservers: [observer],
      home: Scaffold(
        appBar: GlobalAppBar(
          showWorkoutShortcut: show,
          title: 'A very long detail page name',
          leading: const BackButton(),
          actions: const [IconButton(onPressed: null, icon: Icon(Icons.edit))],
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('catalog opened from a workout only shows a running rest', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final session = _Session();
    await tester.pumpWidget(
      ChangeNotifierProvider<LiveWorkoutViewModel>.value(
        value: session,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ExerciseCatalogScreen(
            isSelectionMode: true,
            fromLiveWorkout: true,
          ),
        ),
      ),
    );
    final shortcut = find.descendant(
      of: find.byType(GlobalAppBar),
      matching: find.byIcon(LucideIcons.dumbbell),
    );
    expect(shortcut, findsNothing);
    session.targetRestEndTime = DateTime.now().add(const Duration(seconds: 45));
    session.tick();
    await tester.pump();
    expect(shortcut, findsOneWidget);
    session.targetRestEndTime = DateTime.now().subtract(
      const Duration(seconds: 1),
    );
    session.tick();
    await tester.pump();
    expect(shortcut, findsNothing);
  });

  test(
    'rest deadline controls countdown and overtime until cleared or superseded',
    () {
      final session = _Session();
      final end = DateTime(2026);
      WorkoutClock clock(int ms) => WorkoutClock.fromSession(
        session,
        now: end.add(Duration(milliseconds: ms)),
      );
      expect(clock(0).text, '01:00:09');
      session.targetRestEndTime = end;
      expect(clock(-61000).text, '01:01');
      expect(clock(-1).text, '00:01');
      expect(clock(0).text, '+00:00');
      expect(clock(0).mode, WorkoutClockMode.overdue);
      expect(clock(42000).text, '+00:42');
      session.activeSetTimerId = 3;
      expect(clock(43000).text, '01:17');
      session.activeSetTimerId = null;
      session.targetRestEndTime = null;
      expect(clock(44000).mode, WorkoutClockMode.workout);
    },
  );

  testWidgets(
    'shortcut updates in place and opens the same workout from its bounds',
    (tester) async {
      final session = _Session();
      final observer = _Observer();
      await tester.pumpWidget(_host(session, observer));
      await tester.pumpAndSettle();
      expect(find.text('01:00:09'), findsOneWidget);
      session.targetRestEndTime = DateTime.now().subtract(
        const Duration(seconds: 15),
      );
      session.tick();
      await tester.pump();
      expect(
        tester.widget<Text>(find.text('+00:15')).style?.color,
        const Color(0xFFFF6B78),
      );
      session.activeSetTimerId = 3;
      session.tick();
      await tester.pump();
      final center = tester.getCenter(find.text('01:17'));
      await tester.tap(find.text('01:17'));
      final route = observer.last as CardMorphRoute<void>;
      expect(route.sourceRect!.contains(center), isTrue);
      final screen = route.builder(
        tester.element(find.byType(Scaffold)),
      ) as LiveWorkoutScreen;
      expect(screen.workoutLog, same(session.workoutLog));
      route.navigator!.pop();
      await tester.pumpAndSettle();
      expect(find.text('01:17'), findsOneWidget);
    },
  );

  testWidgets(
    'narrow toolbar keeps actions and collapses the time, then removes the shortcut',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final session = _Session();
      await tester.pumpWidget(_host(session, _Observer()));
      await tester.pumpAndSettle();
      expect(find.text('01:00:09'), findsNothing);
      expect(find.byIcon(LucideIcons.dumbbell), findsOneWidget);
      expect(find.byIcon(Icons.edit), findsOneWidget);
      session.isActive = false;
      session.tick();
      await tester.pump();
      expect(find.byIcon(LucideIcons.dumbbell), findsNothing);
    },
  );
}
