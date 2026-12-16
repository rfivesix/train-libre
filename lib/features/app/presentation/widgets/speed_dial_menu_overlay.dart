import '../../../../util/glass_preferences.dart';

import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../../../../util/design_constants.dart';

class SpeedDialMenuOverlay extends StatelessWidget {
  final Animation<double> animation;
  final List<Map<String, dynamic>> actions;
  final VoidCallback onClose;
  final Function(String) onActionTap;
  final GlobalKey? aiChatActionKey;
  final VoidCallback? onScroll;

  const SpeedDialMenuOverlay({
    super.key,
    required this.animation,
    required this.actions,
    required this.onClose,
    required this.onActionTap,
    this.aiChatActionKey,
    this.onScroll,
  });

  double _safe01(double v) => v.isNaN ? 0.0 : v.clamp(0.0, 1.0).toDouble();

  double _getStretch(double tv) {
    if (tv < 0.7) {
      // Stretch phase: peak stretch at tv = 0.35
      final double t = tv / 0.7;
      return 0.40 * math.sin(t * math.pi);
    } else {
      // Wobble/settle phase: squash slightly, then settle
      final double t = (tv - 0.7) / 0.3; // 0.0 to 1.0
      // 1 full cycle of wobble (compress, expand, settle)
      return -0.15 * math.sin(t * 2 * math.pi) * (1.0 - t);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = GlassPreferences.of(context)
        .apply(DesignConstants.liquidGlassSettings(isDark), premium: true);
    // The glass surfaces and scroll view keep their layout throughout the
    // transition. Only their transforms, the labels and the backdrop change.
    return AnimatedBuilder(
      animation: animation,
      child: Stack(
        children: [
          Positioned(
            bottom: 86,
            right: 16,
            child: Material(
              color: Colors.transparent,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: math.max(
                    0,
                    MediaQuery.sizeOf(context).height -
                        MediaQuery.viewPaddingOf(context).top -
                        94,
                  ),
                ),
                child: NotificationListener<ScrollNotification>(
                  onNotification: (_) {
                    onScroll?.call();
                    return false;
                  },
                  child: SingleChildScrollView(
                    reverse: true,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (var i = 0; i < actions.length; i++)
                              _buildAction(
                                actions[i],
                                actions.length - 1 - i,
                                isDark,
                                settings,
                              ),
                          ],
                        ),
                        if (aiChatActionKey != null &&
                            actions.any(
                              (action) => action['action'] == 'ai_chat',
                            ))
                          Positioned(
                            right: 27.5,
                            top: 37,
                            child: SizedBox(
                              key: aiChatActionKey,
                              width: 1,
                              height: 1,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 16,
            right: 16,
            child: _glassButton(
              isDark: isDark,
              settings: settings,
              onTap: onClose,
              child: RotationTransition(
                turns: animation
                    .drive(CurveTween(curve: Curves.easeOutCubic))
                    .drive(Tween(begin: 0.0, end: 0.375)),
                child: Icon(
                  LucideIcons.plus,
                  semanticLabel: MaterialLocalizations.of(context)
                      .closeButtonTooltip,
                  color: isDark ? Colors.white : Colors.black,
                  size: 28,
                ),
              ),
            ),
          ),
        ],
      ),
      builder: (context, controls) {
        final v = _safe01(animation.value);
        if (v == 0) return const SizedBox.shrink();
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: onClose,
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 6 * v, sigmaY: 6 * v),
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: 0.4 * v * v),
                  ),
                ),
              ),
            ),
            controls!,
          ],
        );
      },
    );
  }

  Widget _buildAction(
    Map<String, dynamic> action,
    int reverseIndex,
    bool isDark,
    LiquidGlassSettings settings,
  ) {
    final interval = Interval(
      (reverseIndex * 0.08).clamp(0.0, 0.7),
      1,
      curve: Curves.easeOutBack,
    );
    const verticalPadding = 6.0;
    const rowHeight = DesignConstants.fabSize + 2 * verticalPadding;
    // Distance from the main FAB centre to the resting centre of this row.
    final distance = 86 - 16 + verticalPadding + reverseIndex * rowHeight;
    final label = Text(
      action['label'],
      style: TextStyle(
        color: isDark ? Colors.white : Colors.black87,
        fontWeight: FontWeight.bold,
        fontSize: 18,
      ),
    );
    return AnimatedBuilder(
      animation: animation,
      child: action['action'] == 'ai_chat'
          ? const SizedBox.square(dimension: DesignConstants.fabSize)
          : _glassButton(
              isDark: isDark,
              settings: settings,
              onTap: () => onActionTap(action['action']),
              child: action['gradient'] == true
                  ? ShaderMask(
                      blendMode: BlendMode.srcIn,
                      shaderCallback: DesignConstants.createAiGradientShader,
                      child: Icon(action['icon'], size: 28),
                    )
                  : Icon(
                      action['icon'],
                      size: 28,
                      color: isDark ? Colors.white : Colors.black,
                    ),
            ),
      builder: (context, button) {
        final t = _safe01(interval.transform(_safe01(animation.value)));
        final labelProgress = ((t - 0.4) / 0.6).clamp(0.0, 1.0);
        final scale = 0.1 + 0.9 * t;
        final stretch = _getStretch(t);
        return Transform.translate(
          offset: Offset(0, (1 - t) * distance),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: verticalPadding),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Opacity(
                  opacity: labelProgress,
                  child: Transform.translate(
                    offset: Offset((labelProgress - 1) * 20, 0),
                    child: label,
                  ),
                ),
                const SizedBox(width: DesignConstants.spacingL),
                Transform.scale(
                  scaleX: scale * (1 - stretch * 0.3),
                  scaleY: scale * (1 + stretch),
                  child: button,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _glassButton({
    required bool isDark,
    required LiquidGlassSettings settings,
    required VoidCallback onTap,
    required Widget child,
  }) {
    const radius = DesignConstants.fabSize / 2;
    return SizedBox.square(
      dimension: DesignConstants.fabSize,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipPath(
            clipper: ShadowOuterClipper(borderRadius: radius, isOval: true),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                boxShadow: DesignConstants.glassShadow(isDark),
              ),
            ),
          ),
          GlassAdaptiveScope(
            maxQuality: DesignConstants.defaultGlassQuality,
            minQuality: DesignConstants.minGlassQuality,
            child: AdaptiveGlass(
              shape: const LiquidOval(),
              settings: settings,
              quality: DesignConstants.defaultGlassQuality,
              useOwnLayer: true,
              isInteractive: false,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onTap,
                  child: Center(child: child),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
