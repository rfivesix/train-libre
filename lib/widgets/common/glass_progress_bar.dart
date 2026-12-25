// lib/widgets/glass_progress_bar.dart
import 'dart:math' as math;

import 'package:figma_squircle/figma_squircle.dart';
import 'package:material_ui/material_ui.dart';

import '../../util/design_constants.dart';

/// A progress bar widget with a glass background and a solid fill color.
///
/// Displays a [label], [unit], current [value], and optional [target].
///
/// When [value] or [target] change, the fill bar and the displayed numeric
/// value animate smoothly to the new position instead of jumping instantly.
class GlassProgressBar extends StatefulWidget {
  /// The descriptive label for the progress (e.g., 'Calories').
  final String label;

  /// The unit of measurement (e.g., 'kcal').
  final String unit;

  /// The current value to display.
  final double value;

  /// The goal or target value; used to calculate progress percentage.
  final double target;

  /// The color of the progress fill.
  final Color color;

  /// The fixed height of the progress bar.
  final double height;

  /// The corner radius for the bar.
  final double borderRadius;

  /// Whether to disable the drop shadow.
  final bool disableShadow;

  /// Optional custom subtitle to display instead of the default "value / target unit".
  final String? customSubtitle;

  /// Number of decimal digits to format the value with. Defaults to 0 (no post-comma).
  final int decimalDigits;

  final Widget? content;

  /// A self-sizing card with the diary progress fill behind custom content.
  const GlassProgressBar.card({
    super.key,
    required double progress,
    required this.color,
    required Widget child,
  }) : value = progress,
       target = 1,
       content = child,
       label = '',
       unit = '',
       height = 0,
       disableShadow = true,
       borderRadius = DesignConstants.borderRadiusL,
       customSubtitle = null,
       decimalDigits = 0;

  const GlassProgressBar({
    super.key,
    required this.label,
    required this.unit,
    required this.value,
    required this.target,
    required this.color,
    this.height = 54.0,
    this.borderRadius = DesignConstants.borderRadiusL,
    this.disableShadow = false,
    this.customSubtitle,
    this.decimalDigits = 0,
  }) : content = null;

  @override
  State<GlassProgressBar> createState() => _GlassProgressBarState();
}

class _GlassProgressBarState extends State<GlassProgressBar> {
  // Track the value we are tweening FROM so we can hand it to
  // TweenAnimationBuilder as the starting point on every change.
  late double _previousValue;
  late double _previousTarget;

  @override
  void initState() {
    super.initState();
    _previousValue = widget.value;
    _previousTarget = widget.target;
  }

  @override
  void didUpdateWidget(GlassProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Store the old rendered values so the tween starts from where the bar
    // visually was, not from 0.
    if (oldWidget.value != widget.value || oldWidget.target != widget.target) {
      _previousValue = oldWidget.value;
      _previousTarget = oldWidget.target;
    }
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      // Tween the raw value (not the clamped progress ratio) so the
      // displayed text number also animates smoothly.
      tween: Tween<double>(begin: _previousValue, end: widget.value),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: _previousTarget, end: widget.target),
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          builder: (context, animatedTarget, _) {
            return _GlassProgressBarPainter(
              content: widget.content,
              label: widget.label,
              unit: widget.unit,
              value: animatedValue,
              target: animatedTarget,
              color: widget.color,
              height: widget.height,
              borderRadius: widget.borderRadius,
              disableShadow: widget.disableShadow,
              customSubtitle: widget.customSubtitle,
              decimalDigits: widget.decimalDigits,
            );
          },
        );
      },
    );
  }
}

/// Pure-display layer — receives already-tweened values and just renders.
class _GlassProgressBarPainter extends StatelessWidget {
  final String label;
  final String unit;
  final double value;
  final double target;
  final Color color;
  final double height;
  final double borderRadius;
  final bool disableShadow;
  final String? customSubtitle;
  final int decimalDigits;

  final Widget? content;
  const _GlassProgressBarPainter({
    required this.content,
    required this.label,
    required this.unit,
    required this.value,
    required this.target,
    required this.color,
    required this.height,
    required this.borderRadius,
    required this.disableShadow,
    this.customSubtitle,
    required this.decimalDigits,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final hasTarget = target > 0;
    final rawProgress = hasTarget ? (value / target) : 0.0;
    final progress = rawProgress.clamp(0.0, 1.0);

    // Text color follows theme brightness: black in light mode, white in dark mode.
    final Color textColor = isDark ? Colors.white : const Color(0xFF1C1C1E);

    // Identical to SummaryCard: same cornerRadius, same cornerSmoothing.
    // NOTE: do not wrap this widget in a LayoutBuilder to derive the radius from
    // the laid-out height — LayoutBuilder reports 0 for intrinsic dimensions, and
    // NutritionSummaryWidget puts these bars inside an IntrinsicHeight, which
    // then collapses the whole grid to zero height.
    final squircleRadius = SmoothBorderRadius(
      cornerRadius: borderRadius,
      cornerSmoothing: 0.6,
    );
    final squircle = SmoothRectangleBorder(borderRadius: squircleRadius);
    final clipper = ShapeBorderClipper(shape: squircle);

    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final effectiveHeight = (textScale > 1.15)
        ? (height * textScale.clamp(1.0, 1.4))
        : height;

    return Container(
      decoration: ShapeDecoration(
        shape: squircle,
        // This is the compact progress-card variant used beside summary
        // cards, so it follows the same flat surface treatment.
        shadows: null,
      ),
      // Outline the light goal card above the fill without changing its layout.
      foregroundDecoration: content != null && !isDark
          ? ShapeDecoration(
              shape: squircle.copyWith(
                side: const BorderSide(color: Color(0x26000000), width: 1),
              ),
            )
          : null,
      child: ClipPath(
        clipper: clipper,
        child: Container(
          height: content == null ? effectiveHeight : null,
          decoration: ShapeDecoration(
            color: isDark ? DesignConstants.summaryCardDarkMode : Colors.white,
            shape: squircle.copyWith(side: BorderSide.none),
          ),
          child: content != null
              ? _GoalFill(progress: progress, color: color, child: content!)
              : LayoutBuilder(
                  builder: (context, constraints) {
                    Widget buildTextContent({required bool isFilled}) {
                      final colorScheme = theme.colorScheme;
                      final primaryColor = textColor;
                      final secondaryColor = isFilled
                          ? (isDark
                                ? Colors.white.withValues(alpha: 0.9)
                                : const Color(0xFF1C1C1E)
                                      .withValues(alpha: 0.85))
                          : colorScheme.onSurface.withValues(alpha: 0.8);

                      // Subtle shadow only in dark mode on filled bar to enhance edge definition
                      final shadows = (isFilled && isDark && value > 0)
                          ? [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.35),
                                offset: const Offset(0, 1),
                                blurRadius: 2.0,
                              ),
                            ]
                          : null;

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: DesignConstants.spacingM,
                          vertical: DesignConstants.spacingXS,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: primaryColor,
                                  shadows: shadows,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                customSubtitle ??
                                    (hasTarget
                                        ? '${value.toStringAsFixed(decimalDigits)} / ${target.toStringAsFixed(0)}${unit.isEmpty ? '' : ' $unit'}'
                                        : '${value.toStringAsFixed(decimalDigits)}${unit.isEmpty ? '' : ' $unit'}'),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: secondaryColor,
                                  shadows: shadows,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        // Layer 1: Unfilled background text content
                        Positioned.fill(
                          child: buildTextContent(isFilled: false),
                        ),

                        // Layer 2: Clipped progress bar + filled text content
                        if (progress > 0)
                          Positioned.fill(
                            child: ClipRect(
                              clipper: _HorizontalProgressClipper(progress),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  DecoratedBox(
                                    decoration: BoxDecoration(color: color),
                                  ),
                                  if (isDark && value > 0)
                                    Positioned.fill(
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.centerLeft,
                                            end: Alignment.centerRight,
                                            colors: [
                                              Colors.black.withValues(
                                                alpha: 0.15,
                                              ),
                                              Colors.transparent,
                                            ],
                                            stops: const [0.0, 0.6],
                                          ),
                                        ),
                                      ),
                                    ),
                                  Positioned.fill(
                                    child: buildTextContent(isFilled: true),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class _HorizontalProgressClipper extends CustomClipper<Rect> {
  final double progress;

  _HorizontalProgressClipper(this.progress);

  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(0, 0, size.width * progress, size.height);
  }

  @override
  bool shouldReclip(_HorizontalProgressClipper oldClipper) {
    return oldClipper.progress != progress;
  }
}

/// Progress fill and fixed pixel grid rendered strictly behind card text.
class _GoalFill extends StatefulWidget {
  final double progress;
  final Color color;
  final Widget child;
  const _GoalFill({
    required this.progress,
    required this.color,
    required this.child,
  });

  @override
  State<_GoalFill> createState() => _GoalFillState();
}

class _GoalFillState extends State<_GoalFill>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_GoalFill oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final running =
        widget.progress > 0 &&
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    if (!running) {
      if (_clock.isAnimating) _clock.stop();
      return;
    }
    // Changing the period preserves the current phase during progress tweens.
    final speed = .16 + .84 * widget.progress * widget.progress;
    final period = Duration(milliseconds: (12000 / speed).round());
    if (!_clock.isAnimating || _clock.duration != period) {
      _clock.duration = period;
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _GoalFillPainter(
        widget.color,
        widget.progress,
        _clock,
        Theme.of(context).brightness,
      ),
      child: RepaintBoundary(child: widget.child),
    ),
  );
}

class _GoalFillPainter extends CustomPainter {
  final Color color;
  final double progress;
  final Animation<double> clock;
  final Brightness brightness;
  _GoalFillPainter(this.color, this.progress, this.clock, this.brightness)
    : super(repaint: clock);

  static const int _gradientStops = 16;
  static const double _edgeCurveSteepness = 6.0;
  // Stable per-cell phases keep the pattern in place across repaints.
  static final _cells = () {
    final random = math.Random(42);
    return List.generate(
      1024,
      (_) => (
        phase: random.nextDouble() * 2 * math.pi,
        cycles: 4 + random.nextInt(3),
        strength: random.nextDouble(),
      ),
    );
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width * progress;
    if (width <= 0 || size.isEmpty) return;
    final paint = Paint();
    // Subtle fill across the bar with an exponential ramp toward the progress
    // boundary so the edge stays prominent while text over it remains readable.
    final rect = Rect.fromLTWH(0, 0, width, size.height);
    final expDenom = math.exp(_edgeCurveSteepness) - 1;
    final edgeBoost = color.a * (1.05 + 0.70 * progress);
    final colors = <Color>[];
    final stops = <double>[];
    for (int s = 0; s <= _gradientStops; s++) {
      final t = s / _gradientStops;
      final expCurve = (math.exp(_edgeCurveSteepness * t) - 1) / expDenom;
      final baseAlpha = color.a * (0.58 + 0.42 * t);
      final alpha = (baseAlpha + edgeBoost * expCurve).clamp(0.0, 0.56);
      colors.add(color.withValues(alpha: alpha));
      stops.add(t);
    }
    paint.shader = LinearGradient(
      colors: colors,
      stops: stops,
    ).createShader(rect);
    canvas.drawRect(rect, paint);
    paint.shader = null;

    canvas.save();
    canvas.clipRect(rect);
    _paintGrid(canvas, rect, paint);
    canvas.restore();
  }

  void _paintGrid(Canvas canvas, Rect rect, Paint paint) {
    const pitch = 8.0;
    const side = 6.0;
    const radius = Radius.circular(1.3);
    final band = math.min(rect.width, 48 + rect.width * .48);
    // Keep the same inset on all three edges. Only the row gaps flex.
    const inset = (pitch - side) / 2;
    if (rect.height < side + 2 * inset) return;
    final rows = (rect.height / pitch).round();
    final rowPitch = rows > 1
        ? (rect.height - side - 2 * inset) / (rows - 1)
        : 0.0;
    final top = rows > 1 ? inset : (rect.height - side) / 2;
    final time = clock.value * 2 * math.pi;
    final dark = brightness == Brightness.dark;
    final intensity = .32 + .68 * progress;

    // Count columns from the fill edge. Only the gray tone and opacity
    // change with time, while the pattern fades into the gradient on the left.
    for (var col = 0; col * pitch < band; col++) {
      final x = rect.right - inset - side - col * pitch;
      final falloff = 1 - col * pitch / band;
      final edge = falloff * falloff;
      // Whole cycles keep the loop seamless at any speed.
      final extraCycles = (14 * edge).round();
      final amplitude = .38 + .47 * edge;
      for (var row = 0; row < rows; row++) {
        final cell = _cells[(col * 37 + row) % _cells.length];
        final weight = cell.strength + .55 * falloff - .72;
        if (weight <= 0) continue;
        final phase = time * (cell.cycles + extraCycles) + cell.phase;
        final pulse = .5 + .5 * intensity * math.cos(phase);
        final gray = (dark ? 125 + 125 * pulse : 185 - 115 * pulse).round();
        final alpha = falloff * weight * (.05 + amplitude * pulse);
        paint.color = Color.fromRGBO(gray, gray, gray, alpha);
        final y = top + row * rowPitch;
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(x, y, side, side), radius),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_GoalFillPainter old) =>
      progress != old.progress ||
      color != old.color ||
      clock != old.clock ||
      brightness != old.brightness;
}
