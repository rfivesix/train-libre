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

/// Animated progress fill and pixel stream rendered strictly behind card text.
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
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 36),
  );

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
    if (running && !_clock.isAnimating) _clock.repeat();
    if (!running && _clock.isAnimating) _clock.stop();
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _GoalFillPainter(widget.color, widget.progress, _clock),
      child: RepaintBoundary(child: widget.child),
    ),
  );
}

class _GoalFillPainter extends CustomPainter {
  final Color color;
  final double progress;
  final Animation<double> clock;
  _GoalFillPainter(this.color, this.progress, this.clock)
    : super(repaint: clock);

  static const int _gradientStops = 16;
  static const double _edgeCurveSteepness = 6.0;
  // Fixed set of 8 larger accent pixels; all extra pixels added as progress
  // climbs toward 100% are small and medium crisp pixels strictly behind text.
  static const List<int> _accentIndices = [3, 12, 27, 48, 75, 110, 155, 210];

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width * progress;
    if (width <= 0 || size.isEmpty) return;
    final intensity = progress * progress;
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
    canvas.clipRect(Rect.fromLTWH(0, 0, width, size.height));
    // Continuous pixel growth from 0% to 100%; density ramps up strongly
    // toward 100% (up to ~450 crisp pixels) with almost all added pixels
    // being small and fine micro-pixels.
    final sizeScale = 0.35 + 0.65 * progress + 0.25 * intensity;
    final count =
        8 + progress * 42 + intensity * 240 + intensity * progress * 160;
    for (int i = 0; i < count; i++) {
      final accentSlot = _accentIndices.indexOf(i);
      final isAccent = accentSlot >= 0;
      final isMedium = !isAccent && i % 5 == 0;
      final isSmall = !isAccent && !isMedium && i % 2 == 0;
      final maxRadius = isAccent
          ? 2.10 + 0.75 * (accentSlot % 4) / 3
          : isMedium
          ? 1.05 + 0.48 * (i % 5) / 4
          : isSmall
          ? 0.65 + 0.30 * (i % 5) / 4
          : 0.38 + 0.24 * (i % 5) / 4;
      final side = maxRadius * sizeScale * 1.75;

      final cycles = isAccent
          ? 4
          : isMedium
          ? 3
          : 2;
      final phase = (i * .618034) % 1;
      final age = (phase + clock.value * cycles) % 1;
      // Blended ease-out trajectory: launches faster out of the glowing right
      // edge and smoothly decelerates toward the back.
      final travel =
          0.72 * (1 - math.pow(1 - age, 2.2).toDouble()) + 0.28 * age;
      final reach = isAccent
          ? 0.78 + 0.22 * (accentSlot % 3) / 2
          : isMedium
          ? 0.42 + 0.56 * ((i * 29) % 13) / 12
          : 0.22 + 0.74 * ((i * 37) % 17) / 16;
      final baseY = (i * .414214 + .07) % 1;
      // Individual per-pixel dual-harmonic sway, gentle buoyancy/sink drift,
      // subtle horizontal current turbulence, and faint size/opacity pulse so
      // every pixel moves organically rather than on one rigid sine wave.
      final freq1 = 1.0 + 1.4 * ((i * 17) % 11) / 10;
      final freq2 = 2.3 + 2.2 * ((i * 23) % 13) / 12;
      final phase1 = ((i * 1.618034) % 1) * 2 * math.pi;
      final phase2 = ((i * 2.718281) % 1) * 2 * math.pi;
      final yAmp = 2.2 + 3.8 * ((i * 13) % 9) / 8;
      final yDrift = (((i * 31) % 19) / 9.0 - 1.0) * 6.5;
      final wave =
          0.68 * math.sin(2 * math.pi * age * freq1 + phase1) +
          0.32 * math.cos(2 * math.pi * age * freq2 + phase2);
      final dy = (wave * yAmp + yDrift * travel) * (0.25 + 0.75 * travel);
      final dx =
          math.sin(2 * math.pi * age * (freq1 * 0.85) + phase2) *
          (0.8 + 2.0 * travel) *
          (i.isEven ? 1.0 : -1.0);
      final sizePulse =
          1.0 + 0.12 * math.sin(2 * math.pi * age * freq2 + phase1);
      final shimmer =
          0.88 + 0.12 * math.cos(2 * math.pi * age * freq2 + phase2);
      final animatedSide = side * sizePulse;
      final birthFade = math.min(1.0, count - i);
      final lifeFade = math.pow(1 - age, 1.2).toDouble();
      final point = Offset(
        width +
            animatedSide * 0.5 -
            travel * (width * reach + animatedSide) +
            dx,
        baseY * size.height + dy,
      );
      final baseOpacity = isAccent
          ? 0.94
          : isMedium
          ? 0.80
          : isSmall
          ? 0.66
          : 0.52;
      final alpha =
          (lifeFade *
                  birthFade *
                  baseOpacity *
                  shimmer *
                  (0.72 + 0.28 * progress))
              .clamp(0.0, 1.0);
      if (alpha <= 0.01) continue;
      paint.color = color.withValues(alpha: alpha);
      canvas.drawRect(
        Rect.fromCenter(
          center: point,
          width: animatedSide,
          height: animatedSide,
        ),
        paint,
      );
    }
    _paintEdgePixels(canvas, rect, paint);
    canvas.restore();
  }

  // Short flights build up density at the boundary independently of the
  // larger pixels that travel across the full card.
  void _paintEdgePixels(Canvas canvas, Rect rect, Paint paint) {
    final band = math.min(96.0, rect.width);
    final count = rect.height * band * (.035 + .029 * progress);
    final sizeScale = .55 + .85 * progress * progress;
    for (int i = 0; i < count; i++) {
      final age = (i * .618034 + clock.value * (7 + i % 6)) % 1;
      final reach = band * (.25 + .75 * ((i * .754878) % 1));
      final side = (.8 + 1.15 * ((i * .56984) % 1)) * sizeScale;
      final x = rect.right - age * reach;
      final y =
          rect.height * ((i * .414214 + .13) % 1) + 2.5 * math.sin(i + age * 6);
      final fade = math.min(1.0, age * 33) * (1 - age);
      paint.color = color.withValues(
        alpha: .82 * fade * math.min(1.0, count - i),
      );
      canvas.drawRect(
        Rect.fromCenter(center: Offset(x, y), width: side, height: side),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_GoalFillPainter old) =>
      progress != old.progress || color != old.color || clock != old.clock;
}
