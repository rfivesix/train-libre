import 'dart:ui' as ui;
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../services/haptic_feedback_service.dart';
import '../../../../widgets/common/goal_pixel_grid.dart';

/// Both the painter and haptics follow these irregular accents. Skip missed
/// beats after a pause instead of sending a burst of delayed impacts.
class GoalPixelRhythm {
  static const _full = [
    .08,
    .17,
    .225,
    .30,
    .34,
    .405,
    .438,
    .49,
    .56,
    .594,
    .65,
    .69,
    .76,
    .815,
    .89,
    .954,
  ];
  static const _small = [.11, .24, .31, .43, .49, .62, .77];
  int _last = -1;

  void tick(double t, {required bool full}) {
    final beats = full ? _full : _small;
    final index = beats.lastIndexWhere((beat) => beat <= t);
    if (index <= _last) return;
    _last = index;
    if (t - beats[index] > .03) return;
    final haptics = HapticFeedbackService.instance;
    if (full && index >= 5 && index <= 12 && index.isOdd) {
      haptics.strongImpact();
    } else if (full && index >= 3 && index < 14 || !full && index == 4) {
      haptics.chartSelectionFeedback();
    } else if (index.isEven) {
      haptics.selectionFeedback();
    } else {
      haptics.lightImpact();
    }
  }

  static double accent(double t, bool full) {
    final beats = full ? _full : _small;
    final i = beats.lastIndexWhere((beat) => beat <= t);
    return i < 0 ? 0 : math.max(0, 1 - (t - beats[i]) * 24);
  }
}

// Each cell shrinks over 54 logical pixels, staggered by up to 24
// either way. The mask spans that entire band, including the first and
// last cells, even when the tap is close to a corner.
const _shrinkWidth = 54.0;
const _stagger = 24.0;
const _bandWidth = _shrinkWidth + 2 * _stagger;

double _revealRadius(Size size, Offset origin, double t) {
  final dx = math.max(origin.dx, size.width - origin.dx);
  final dy = math.max(origin.dy, size.height - origin.dy);
  final progress = const Interval(.85, 1, curve: Curves.easeInOut).transform(t);
  return (math.sqrt(dx * dx + dy * dy) + _bandWidth) * progress -
      _shrinkWidth -
      _stagger;
}

class GoalRevealMask extends StatelessWidget {
  final Animation<double> time;
  final Offset? origin;
  final Widget child;
  const GoalRevealMask({
    super.key,
    required this.time,
    required this.origin,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: time,
    child: child,
    builder: (_, content) {
      final center = origin;
      if (center == null || time.value >= 1) return content!;
      if (time.value <= .85) return Opacity(opacity: 0, child: content);
      return ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) {
          final radius = _revealRadius(bounds.size, center, time.value);
          final outer = math.max(.001, radius + _shrinkWidth + _stagger);
          final inner = math.max(0.0, outer - _bandWidth);
          final peak = (outer / _bandWidth).clamp(0.0, 1.0);
          return ui.Gradient.radial(
            center,
            outer,
            [
              for (var i = 0; i <= 16; i++)
                Colors.white.withValues(
                  alpha: Curves.easeInOut.transform(peak * (1 - i / 16)),
                ),
            ],
            [
              for (var i = 0; i <= 16; i++)
                (inner + (outer - inner) * (i / 16)) / outer,
            ],
          );
        },
        child: content,
      );
    },
  );
}

/// One seed per celebration. Every cell draws again at staggered intervals.
/// Interpolating the decisions avoids flicker and keeps odds frame-rate independent.
class GoalPixelScatter {
  final int seed;
  GoalPixelScatter({int? seed}) : seed = seed ?? math.Random().nextInt(1 << 30);

  static double _draw(int value) {
    var x = value & 0x7fffffff;
    x = ((x ^ (x >> 16)) * 0x45d9f3b) & 0x7fffffff;
    x = ((x ^ (x >> 16)) * 0x45d9f3b) & 0x7fffffff;
    return (x ^ (x >> 16)) / 2147483648.0;
  }

  // A moving wave must not switch a whole group on in a single frame.
  // Keep the ramp symmetric so its expected brightness still equals chance.
  static double _activation(double draw, double chance) {
    if (chance <= 0 || chance >= 1) return chance;
    final width = math.min(.22, math.min(chance, 1 - chance));
    final x = (.5 + (chance - draw) / (2 * width)).clamp(0.0, 1.0);
    return x * x * (3 - 2 * x);
  }

  double sample(int col, int row, double seconds, double chance) {
    final key = seed + col * 73856093 + row * 19349663;
    final clock = seconds * .64 + _draw(key);
    final step = clock.floor();
    final offset = clock - step;
    final blend = offset * offset * (3 - 2 * offset);
    final draw = key + (step + 1) * 83492791;
    final a = _activation(_draw(draw), chance);
    final b = _activation(_draw(draw + 83492791), chance);
    return a + (b - a) * blend;
  }
}

class GoalPixelWave extends CustomPainter {
  // Sample a fixed random table along independent, continuous cell timelines.
  // No per-frame randomness, so the shimmer stays smooth even at low frame rates.
  static final _noise = () {
    final random = math.Random(173);
    return List<double>.generate(65536, (_) => random.nextDouble());
  }();

  static double _shimmer(int seed, double position) {
    final step = position.floor();
    final offset = position - step;
    final mix = offset * offset * (3 - 2 * offset);
    final a = _noise[(seed + step) & 65535];
    final b = _noise[(seed + step + 1) & 65535];
    return a + (b - a) * mix;
  }

  final Animation<double> time;
  final Animation<double>? drift;
  final GoalPixelScatter? scatterField;
  final Rect? source;
  final Offset? revealOrigin;
  final Color color;
  final double? fraction;
  GoalPixelWave(
    this.time,
    this.color, {
    this.source,
    this.revealOrigin,
    this.fraction,
    this.drift,
    this.scatterField,
  }) : super(repaint: Listenable.merge([time, drift]));

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    if (t <= 0 || (t >= 1 && source != null) || size.isEmpty) return;
    final full = source != null;
    final seconds = (drift?.value ?? t) * 16;
    final field = scatterField;
    final screen = Offset.zero & size;
    final bar =
        source ??
        Rect.fromLTWH(0, 0, size.width * (fraction ?? 1), size.height);
    if (bar.isEmpty) return;
    final grid = GoalPixelGrid(bar.height);
    // Full-screen haptic accents must never flash the entire display.
    final accent = full ? 0.0 : GoalPixelRhythm.accent(t, false);
    final origin = revealOrigin ?? bar.center;
    final radius = full ? _revealRadius(size, origin, t) : 0.0;
    final fade = full
        ? 1.0
        : 1 -
              .34 *
                  const Interval(.48, 1, curve: Curves.easeInOut).transform(t);
    final phaseClock = (drift?.value ?? 0) * 2 * math.pi;
    final energy = full
        ? .38 + .62 * const Interval(.18, .65).transform(t)
        : 1.0;
    final reach = full
        ? math
              .max(bar.top, size.height - bar.bottom)
              .clamp(1.0, double.infinity)
        : 1.0;
    final spread =
        .055 * const Interval(.21, .32).transform(t) +
        .078 * const Interval(.32, .43).transform(t) +
        .105 * const Interval(.43, .54).transform(t) +
        .762 * const Interval(.54, .85).transform(t);
    final paint = Paint();
    canvas.save();
    if (!full) canvas.clipRect(bar);
    final bounds = full ? screen : bar;
    final scatter = const Interval(.10, .32).transform(t);
    const pitch = GoalPixelGrid.pitch;
    const side = GoalPixelGrid.side;
    for (
      var col = ((bar.right - bounds.right) / pitch).floor();
      col * pitch < bar.right - bounds.left;
      col++
    ) {
      final x = bar.right - GoalPixelGrid.inset - side - col * pitch;
      for (
        var row = ((bounds.top - bar.top) / grid.rowPitch).floor();
        row * grid.rowPitch < bounds.bottom - bar.top;
        row++
      ) {
        final y = bar.top + grid.top + row * grid.rowPitch;
        final cell = GoalPixelGrid.cell(col, row);
        final phase = cell.phase;
        // Only vertical distance affects the odds, even at the screen edges.
        final outside = math.max(bar.top - y - 3, y + 3 - bar.bottom);
        final delay = cell.strength * .085;
        final gap = outside / reach * .80 - spread;
        final ahead = math.max(0.0, gap);
        final density = (.003 + .085 / (1 + 230 * ahead * ahead)) * scatter;
        final distance = (-gap / .20).clamp(0.0, 1.0);
        final front = distance * distance * (3 - 2 * distance);
        final chance = density + (1 - density) * front;
        final activation = outside > 0 && field != null
            ? (chance >= 1 ? 1.0 : field.sample(col, row, seconds, chance))
            : ((t -
                          delay -
                          (1 - (x - bar.left) / bar.width) *
                              (full ? 0.20 : .37)) *
                      8)
                  .clamp(0.0, 1.0);
        if (activation <= 0) continue;
        var scale = 1.0;
        var edge = 0.0;
        if (full && t > .85) {
          final dx = x + 3 - origin.dx;
          final dy = y + 3 - origin.dy;
          final distance = math.sqrt(dx * dx + dy * dy) - radius;
          final local =
              (distance + (2 * cell.strength - 1) * _stagger) / _shrinkWidth;
          if (local <= 0) continue;
          scale = local.clamp(0.0, 1.0);
          edge = 4 * scale * (1 - scale);
        }
        final double light;
        if (full) {
          final seed = (phase * 10000).floor() + (field?.seed ?? 0);
          final speed = .68 + cell.strength * .64;
          final variation = _shimmer(seed + 17003, seconds * .37 + phase);
          final value = _shimmer(
            seed,
            seconds * speed + phase + .55 * variation,
          );
          light = value * value * (.7 + .3 * variation) + .26 * edge;
        } else {
          final phaseOffset =
              phaseClock * (cell.cycles - 1 + (cell.strength * 4).round());
          final burst = Curves.easeInOut.transform(t) * (8 + cell.strength * 7);
          final flicker = .5 + .5 * math.sin(phase + phaseOffset + burst);
          light = flicker * flicker;
        }
        final alpha =
            ((.025 + .94 * light + accent * .13) * activation * fade * energy)
                .clamp(0.0, 1.0);
        paint.color = color.withValues(alpha: alpha);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, side, side).deflate(side * (1 - scale) / 2),
            const Radius.circular(1.3),
          ),
          paint,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(GoalPixelWave old) =>
      scatterField != old.scatterField ||
      time != old.time ||
      drift != old.drift ||
      source != old.source ||
      revealOrigin != old.revealOrigin ||
      fraction != old.fraction ||
      color != old.color;
}
