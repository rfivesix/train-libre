import 'dart:async';

import 'dart:math' as math;

import 'package:provider/provider.dart';

import '../../analytics/domain/models/chart_data_point.dart';
import '../domain/repositories/profile_repository.dart';

import 'package:material_ui/material_ui.dart';

import '../../../core/infrastructure/share_service.dart';
import '../../../generated/app_localizations.dart';
import '../../../util/design_constants.dart';
import '../../../services/haptic_feedback_service.dart';
import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../domain/models/goal_milestone.dart';
import '../domain/models/goal_model.dart';
import '../domain/repositories/goal_repository.dart';
import 'create_goal_flow.dart';
import 'widgets/goal_result_card.dart';
import 'widgets/goal_pixel_wave.dart';

class GoalResultScreen extends StatefulWidget {
  final Goal goal;
  final GoalMilestone result;
  final IGoalRepository? repository;
  final Rect? source;
  const GoalResultScreen({
    super.key,
    required this.goal,
    required this.result,
    required this.repository,
    this.source,
  });

  /// A null repository is a preview and cannot start a real goal flow.
  static Future<bool?> show(
    BuildContext context, {
    required Goal goal,
    required GoalMilestone result,
    required Rect source,
    required IGoalRepository? repository,
  }) {
    return Navigator.of(context).push<bool>(
      PageRouteBuilder<bool>(
        opaque: false,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (_, _, _) => ScaffoldMessenger(
          child: GoalResultScreen(
            goal: goal,
            result: result,
            repository: repository,
            source: source,
          ),
        ),
      ),
    );
  }

  @override
  State<GoalResultScreen> createState() => _GoalResultScreenState();
}

class _GoalResultScreenState extends State<GoalResultScreen>
    with TickerProviderStateMixin {
  List<ChartDataPoint>? _history;

  @override
  void initState() {
    super.initState();
    unawaited(_loadHistory());
  }

  Future<void> _loadHistory() async {
    final result = widget.result;
    final start = DateUtils.dateOnly(widget.goal.startDate);
    final end = result.date;
    final points = <ChartDataPoint>[
      ChartDataPoint(date: start, value: result.start),
    ];
    if (end.isAfter(start)) {
      if (widget.repository == null) {
        // The Nutrition Lab never reads personal measurements.
        final random = math.Random(97);
        final count = math.min(80, end.difference(start).inDays);
        for (var i = 1; i < count; i++) {
          final t = i / count;
          points.add(
            ChartDataPoint(
              date: start.add(end.difference(start) * t),
              value:
                  result.start +
                  (result.weight - result.start) * t +
                  .34 * math.sin(17 * t) +
                  random.nextDouble() -
                  .5,
            ),
          );
        }
      } else {
        try {
          final profile = context.read<IProfileRepository?>();
          final rows = await profile?.getChartDataForTypeAndRange(
            'weight',
            DateTimeRange(start: start, end: end),
          );
          for (final row in rows ?? const <ChartDataPoint>[]) {
            if (row.date.isAfter(start) &&
                row.date.isBefore(end) &&
                row.value.isFinite) {
              points.add(row);
            }
          }
        } catch (error) {
          debugPrint('Goal history unavailable: $error');
        }
      }
      points.add(ChartDataPoint(date: end, value: result.weight));
    }
    if (mounted) setState(() => _history = points);
  }

  final _image = GlobalKey();
  late final _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3800),
  );
  late final _drift = AnimationController.unbounded(vsync: this);
  Duration _previous = Duration.zero;
  // Integrate speed independently of the reveal, including time spent waiting.
  late final _clock = createTicker((elapsed) {
    // Avoid skipping through several shimmer phases after a stalled frame.
    final seconds = ((elapsed - _previous).inMicroseconds / 1e6).clamp(
      0.0,
      .05,
    );
    _previous = elapsed;
    if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed &&
        ModalRoute.isCurrentOf(context) == true) {
      _haptics.tick(elapsed, _animation.value);
    } else {
      _haptics.stop();
    }
    final speed = 1 + 2.5 * _animation.value;
    _drift.value += seconds * speed / 16;
  });
  Timer? _hint;
  bool _showHint = false;

  void _scheduleHint() {
    if (!mounted || _taps >= 4) return;
    _hint?.cancel();
    _hint = Timer(const Duration(seconds: 5), () {
      if (mounted && _animation.value < 1) setState(() => _showHint = true);
    });
  }

  int _taps = 0;
  bool _started = false;
  final _haptics = GoalCompletionHaptics();
  final _scatter = GoalPixelScatter();
  bool _sharing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.source == null || MediaQuery.disableAnimationsOf(context)) {
      _started = true;
      _hint?.cancel();
      _haptics.stop();
      _clock.stop();
      _animation.value = 1;
    } else if (!_started) {
      _started = true;
      _animation.addListener(_onFrame);
      unawaited(_haptics.prepare());
      _clock.start();
      _animation
          .animateTo(.32, duration: const Duration(milliseconds: 1600))
          .then((_) => _scheduleHint());
    }
  }

  void _onFrame() {
    if (_animation.value == 1) {
      _haptics.stop();
      _clock.stop();
    }
    if (!_animation.isAnimating && mounted) setState(() {});
  }

  Offset? _revealOrigin;

  void _advance(TapUpDetails details) {
    if (_animation.isAnimating || _taps >= 4) return;
    _hint?.cancel();
    setState(() {
      _showHint = false;
      _taps++;
      if (_taps == 4) _revealOrigin = details.localPosition;
    });
    final feedback = HapticFeedbackService.instance;
    if (_taps == 1) {
      feedback.lightImpact();
    } else if (_taps == 2) {
      feedback.chartSelectionFeedback();
    } else {
      feedback.strongImpact();
    }
    _animation
        .animateTo(
          const [.43, .54, .85, 1.0][_taps - 1],
          duration: Duration(
            milliseconds: const [520, 520, 1850, 1550][_taps - 1],
          ),
          curve: _taps == 4 ? Curves.linear : Curves.easeInOutSine,
        )
        .then((_) => _scheduleHint());
  }

  @override
  void dispose() {
    _hint?.cancel();
    _haptics.stop();
    _clock.dispose();
    _drift.dispose();
    _animation.dispose();
    super.dispose();
  }

  Future<void> _share() async {
    final history = _history;
    if (_sharing || history == null) return;
    final media = MediaQuery.of(context);
    final theme = Theme.of(context);
    final entry = OverlayEntry(
      builder: (_) => Positioned(
        left: -360,
        top: 0,
        width: 360,
        height: 450,
        child: RepaintBoundary(
          key: _image,
          child: MediaQuery(
            data: media.copyWith(
              size: const Size(360, 450),
              textScaler: TextScaler.noScaling,
            ),
            child: Theme(
              data: theme.copyWith(
                colorScheme: const ColorScheme.dark(
                  primary: DesignConstants.brandAccentColor,
                ),
              ),
              child: Material(
                color: Colors.black,
                child: GoalResultCard(
                  goal: widget.goal,
                  result: widget.result,
                  points: history,
                  export: true,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    Overlay.of(context, rootOverlay: true).insert(entry);
    setState(() => _sharing = true);
    try {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      await const ShareService().shareWidgetAsImage(_image);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.shareFailed)),
        );
      }
    } finally {
      entry.remove();
      entry.dispose();
      if (mounted) setState(() => _sharing = false);
    }
  }

  Future<void> _next(bool maintain) async {
    if (widget.repository == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.weeklyReviewPreviewNoChanges,
          ),
        ),
      );
      return;
    }
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            CreateGoalFlow(repository: widget.repository, maintain: maintain),
      ),
    );
    if (mounted && saved == true) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final done = _animation.value == 1;
    return PopScope(
      canPop: done,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: done ? null : _advance,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Hide the old labels before revealing the new ones under the wave.
            if (!done)
              FadeTransition(
                opacity: _animation.drive(
                  CurveTween(curve: const Interval(.34, .67)),
                ),
                child: ColoredBox(
                  color: Theme.of(context).scaffoldBackgroundColor,
                ),
              ),
            IgnorePointer(
              ignoring: !done,
              child: ExcludeSemantics(
                excluding: !done,
                child: GoalRevealMask(
                  time: _animation,
                  origin: _revealOrigin ?? widget.source?.center,
                  child: Scaffold(
                    extendBodyBehindAppBar: true,
                    appBar: GlobalAppBar(
                      title: strings.reviewStatusTargetReached,
                    ),
                    body: SafeArea(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(
                          DesignConstants.screenPaddingHorizontal,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_history case final history?)
                              GoalResultCard(
                                goal: widget.goal,
                                result: widget.result,
                                points: history,
                              )
                            else
                              const SizedBox(
                                height: 400,
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                            const SizedBox(height: 20),
                            AppButton.primary(
                              label: strings.shareAsImage,
                              onPressed: _sharing || _history == null
                                  ? null
                                  : _share,
                            ),
                            if (widget.goal.isActive) ...[
                              const SizedBox(height: 12),
                              AppButton.secondary(
                                label: strings.goalPresetMaintainWeight,
                                onPressed: () => _next(true),
                              ),
                              const SizedBox(height: 12),
                              AppButton.secondary(
                                label: strings.goalNewAction,
                                onPressed: () => _next(false),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (!done)
              RepaintBoundary(
                child: CustomPaint(
                  painter: GoalPixelWave(
                    _animation,
                    Colors.white,
                    drift: _drift,
                    scatterField: _scatter,
                    revealOrigin: _revealOrigin,
                    source: widget.source,
                  ),
                ),
              ),
            if (!done && _showHint && _taps < 4)
              Positioned(
                left: 0,
                right: 0,
                top: (widget.source!.center.dy - 64).clamp(
                  0.0,
                  MediaQuery.sizeOf(context).height - 128,
                ),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOut,
                  builder: (_, value, child) =>
                      Opacity(opacity: value, child: child),
                  child: Material(
                    type: MaterialType.transparency,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 128),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x00101010),
                            Color(0xED101010),
                            Color(0xED101010),
                            Color(0x00101010),
                          ],
                          stops: [0, .35, .65, 1],
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            strings.goalTapToContinue,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (var i = 0; i < 4; i++)
                                Container(
                                  width: 6,
                                  height: 6,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(1.3),
                                    color: i <= _taps
                                        ? Colors.white
                                        : Colors.white38,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
