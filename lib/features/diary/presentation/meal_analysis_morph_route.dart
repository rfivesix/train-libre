// lib/features/diary/presentation/meal_analysis_morph_route.dart

import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../generated/app_localizations.dart';

/// Slow-motion debugging switch:
/// Set to 10.0 for 10x slow-motion. Set back to 1.0 for normal speed.
const double kMealAnalysisMorphDebugSlowdown = 1.0;

/// A custom container morph route that transitions the "Analyze" button:
/// 1. Contracts into a compact circle as it glides up to the center.
/// 2. Warps/blooms from the circle into the living neural cloud orb.
class MealAnalysisMorphRoute<T> extends PageRoute<T> {
  final WidgetBuilder builder;
  final Rect? sourceRect;
  final BuildContext? sourceContext;
  final String? sourceLabel;
  final GlobalKey? targetKey;
  final Duration _duration;

  MealAnalysisMorphRoute({
    required this.builder,
    this.sourceRect,
    this.sourceContext,
    this.sourceLabel,
    this.targetKey,
    super.settings,
    Duration? duration,
  }) : _duration =
           duration ??
           Duration(
             milliseconds: (480 * kMealAnalysisMorphDebugSlowdown).round(),
           );

  @override
  bool get opaque => true;

  @override
  bool get barrierDismissible => false;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => _duration;

  @override
  Duration get reverseTransitionDuration => _duration == Duration.zero
      ? Duration.zero
      : const Duration(milliseconds: 260);

  // The offstage layout pass can report a completed proxy animation before
  // the actual flight starts. Use this clock for the orb hand-off.
  Animation<double> get flightAnimation => controller!.view;

  Rect? _cachedSourceRect;

  static Rect? measureRect(BuildContext? context) {
    if (context == null || !context.mounted) return null;
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.hasSize || !renderBox.attached) {
      return null;
    }
    final offset = renderBox.localToGlobal(Offset.zero);
    return offset & renderBox.size;
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return builder(context);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    if (animation.status == AnimationStatus.reverse) {
      return FadeTransition(
        opacity: animation.drive(CurveTween(curve: Curves.easeOutCubic)),
        child: child,
      );
    }

    _cachedSourceRect ??= sourceRect ?? measureRect(sourceContext);
    final Size screen = MediaQuery.sizeOf(context);

    final Rect startRect =
        _cachedSourceRect ??
        Rect.fromLTWH(16, screen.height - 70, screen.width - 32, 46);

    return _MealAnalysisMorphTransition(
      animation: flightAnimation,
      sourceRect: startRect,
      sourceLabel: sourceLabel,
      targetKey: targetKey,
      child: child,
    );
  }
}

class _MealAnalysisMorphTransition extends StatelessWidget {
  final Animation<double> animation;
  final Rect sourceRect;
  final String? sourceLabel;
  final GlobalKey? targetKey;
  final Widget child;

  const _MealAnalysisMorphTransition({
    required this.animation,
    required this.sourceRect,
    required this.sourceLabel,
    required this.targetKey,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final Size screen = MediaQuery.sizeOf(context);

    final double orbSize = (screen.width * 0.78).clamp(260.0, 360.0);
    final fallback = Offset(screen.width / 2, screen.height * 0.40);
    final double circleDiameter = 124.0 * (orbSize / 280.0);

    final Color accentColor = theme.colorScheme.primary;
    final Color circleColor = isDark ? Colors.white : const Color(0xFF09090B);

    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, page) {
        final double raw = animation.value.clamp(0.0, 1.0);
        // Lay out the page offstage so safe areas, model labels and font
        // scaling are already reflected in the destination on the next tick.
        final cloudCenter =
            MealAnalysisMorphRoute.measureRect(targetKey?.currentContext)
                ?.center ??
            fallback;
        final double t = Curves.easeInOutCubic.transform(raw);

        // Position: glides smoothly from sourceRect.center to cloudCenter
        final Offset currentCenter = Offset.lerp(
          sourceRect.center,
          cloudCenter,
          t,
        )!;

        // Size: contracts smoothly from button bounds to exact circleDiameter
        final double currentWidth = lerpDouble(
          sourceRect.width,
          circleDiameter,
          Curves.easeOutCubic.transform(t),
        )!;

        final double currentHeight = lerpDouble(
          sourceRect.height,
          circleDiameter,
          Curves.easeOutCubic.transform(t),
        )!;

        final double currentRadius = math.min(currentWidth, currentHeight) / 2;

        // Button text / icon fades out early in flight
        final double buttonContentOpacity = (1.0 - (t / 0.25)).clamp(0.0, 1.0);

        // Color transition from button accent to circle color
        final Color currentColor = Color.lerp(accentColor, circleColor, t)!;

        return Stack(
          fit: StackFit.expand,
          children: [
            Offstage(offstage: raw < 1, child: page),
            if (raw < 1)
              ColoredBox(
                color:
                    (isDark ? const Color(0xFF07090E) : const Color(0xFFF8FAFC))
                        .withValues(alpha: t),
              ),

            // 2. The ONLY morphing button-to-circle shape gliding from bottom to center
            if (raw < 1)
              Positioned(
                left: currentCenter.dx - (currentWidth / 2),
                top: currentCenter.dy - (currentHeight / 2),
                width: currentWidth,
                height: currentHeight,
                child: Stack(
                  fit: StackFit.expand,
                  alignment: Alignment.center,
                  children: [
                    // Base circle / pill
                    Container(
                      decoration: BoxDecoration(
                        color: currentColor,
                        borderRadius: BorderRadius.circular(currentRadius),
                        boxShadow: [
                          BoxShadow(
                            color: accentColor.withValues(
                              alpha: (1.0 - t) * 0.35,
                            ),
                            blurRadius: 16,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),

                    // Button Text & Icon (fades out as it contracts into circle)
                    if (buttonContentOpacity > 0.0)
                      Opacity(
                        opacity: buttonContentOpacity,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              LucideIcons.sparkles,
                              size: 18,
                              color: isDark
                                  ? const Color(0xFF12120F)
                                  : Colors.white,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                sourceLabel ??
                                    AppLocalizations.of(context)
                                        ?.aiCaptureAnalyzeText ??
                                    '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  color: isDark
                                      ? const Color(0xFF12120F)
                                      : Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
