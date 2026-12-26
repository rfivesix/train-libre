import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widgets/common/glass_progress_bar.dart';
import 'goal_pixel_wave.dart';

class GoalMilestoneBadge extends StatefulWidget {
  final int percent;
  final VoidCallback onDismiss;
  const GoalMilestoneBadge({
    super.key,
    required this.percent,
    required this.onDismiss,
  });

  @override
  State<GoalMilestoneBadge> createState() => _GoalMilestoneBadgeState();
}

class _GoalMilestoneBadgeState extends State<GoalMilestoneBadge>
    with TickerProviderStateMixin {
  late final _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 16),
  );
  late final _opacity = AnimationController(
    vsync: this,
    value: 1,
    duration: const Duration(milliseconds: 450),
  );
  late final AnimationController _pulse;
  final _rhythm = GoalPixelRhythm();
  bool _started = false;
  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );
    _pulse.addListener(() => _rhythm.tick(_pulse.value, full: false));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _drift.stop();
      _pulse.value = 1;
      _started = true;
    } else if (!_started) {
      _started = true;
      _drift.repeat();
      _pulse.forward();
    }
  }

  @override
  void dispose() {
    _opacity.dispose();
    _drift.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final label = NumberFormat.percentPattern(
      Localizations.localeOf(context).toString(),
    ).format(widget.percent / 100);
    final fraction = widget.percent / 100;
    return GestureDetector(
      onTap: () async {
        if (_opacity.isAnimating) return;
        if (!reduce) await _opacity.reverse();
        if (mounted) widget.onDismiss();
      },
      behavior: HitTestBehavior.opaque,
      child: FadeTransition(
        opacity: _opacity,
        child: GlassProgressBar.card(
          progress: fraction,
          color: theme.colorScheme.primary.withValues(
            alpha: theme.brightness == Brightness.dark ? 0.19 : .14,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (!reduce)
                CustomPaint(
                  painter: GoalPixelWave(
                    _pulse,
                    Colors.white,
                    fraction: fraction,
                    drift: _drift,
                  ),
                ),
              Align(
                alignment: Alignment.centerRight,
                child: FractionallySizedBox(
                  widthFactor: 1 - fraction,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: FadeTransition(
                      opacity: _pulse.drive(
                        CurveTween(curve: const Interval(.16, .42)),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          style: theme.textTheme.headlineLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
