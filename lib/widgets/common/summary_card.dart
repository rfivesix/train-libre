import 'package:figma_squircle/figma_squircle.dart';
import 'package:material_ui/material_ui.dart';

import '../../util/design_constants.dart';

/// A standardized card for displaying summary information with a glass aesthetic.
///
/// Automatically adapts its background color and transparency to the current theme.
class SummaryCard extends StatelessWidget {
  /// The main content to display inside the card.
  final Widget child;

  /// Internal padding for the [child].
  final EdgeInsetsGeometry padding;

  /// Optional margin for the card container.
  final EdgeInsetsGeometry margin;

  /// Optional tap handler for the card.
  final VoidCallback? onTap;

  /// Whether to disable the drop shadow.
  final bool disableShadow;

  /// Whether to show the standard soft card shadow.
  final bool showShadow;

  /// Optional background color override.
  final Color? backgroundColor;

  /// Optional gradient painted across the full card behind its padded content.
  final Gradient? backgroundGradient;

  /// Whether to use the secondary surface color (tertiarySystemGroupedBackground in iOS).
  final bool useSecondarySurface;

  /// Optional outline for emphasizing a summary card.
  final Color? borderColor;

  /// Outline width when [borderColor] is provided.
  final double borderWidth;

  const SummaryCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(DesignConstants.spacingM),
    this.margin = const EdgeInsets.symmetric(vertical: 6.0),
    this.onTap,
    this.disableShadow = false,
    this.showShadow = false,
    this.backgroundColor,
    this.backgroundGradient,
    this.useSecondarySurface = false,
    this.borderColor,
    this.borderWidth = 1,
  });

  static const SmoothBorderRadius _squircleRadius = SmoothBorderRadius.all(
    SmoothRadius(
      cornerRadius: DesignConstants.borderRadiusL,
      cornerSmoothing: 0.6,
    ),
  );
  static const SmoothRectangleBorder _squircle = SmoothRectangleBorder(
    borderRadius: _squircleRadius,
  );
  static const ShapeBorderClipper _clipper = ShapeBorderClipper(
    shape: _squircle,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final defaultBg = isDark
        ? (useSecondarySurface
              ? DesignConstants.summaryCardSecondaryDarkMode
              : DesignConstants.summaryCardDarkMode)
        : (useSecondarySurface
              ? DesignConstants.summaryCardSecondaryLightMode
              : Colors.white);
    final cardBg = backgroundColor ?? defaultBg;

    final Color inputFill;
    if (isDark) {
      inputFill =
          theme.inputDecorationTheme.fillColor ?? const Color(0xFF2C2C2E);
    } else {
      // In light mode:
      // If the card background is white (the default for summary cards),
      // nested form inputs and dropdowns must take the contrasting secondary
      // surface color (#F2F2F7) to prevent white-on-white blending.
      // If the card already uses the secondary surface (#F2F2F7), nested inputs
      // take white.
      final isWhiteCard =
          (cardBg == Colors.white ||
              cardBg.toARGB32() == 0xFFFFFFFF ||
              cardBg.computeLuminance() > 0.95) &&
          cardBg != DesignConstants.summaryCardSecondaryLightMode;
      inputFill = isWhiteCard
          ? DesignConstants.summaryCardSecondaryLightMode
          : Colors.white;
    }

    final cardTheme = theme.copyWith(
      cardColor: cardBg,
      inputDecorationTheme: theme.inputDecorationTheme.copyWith(
        fillColor: inputFill,
      ),
    );

    final shape = borderColor == null
        ? _squircle
        : _squircle.copyWith(
            side: BorderSide(color: borderColor!, width: borderWidth),
          );

    final content = Padding(
      padding: padding,
      child: Material(
        color: Colors.transparent,
        child: Theme(data: cardTheme, child: child),
      ),
    );

    final card = Padding(
      padding: margin,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: cardBg,
          shape: shape,
          shadows: showShadow && !disableShadow
              ? (isDark
                    ? [
                        BoxShadow(
                          color: cardBg.withValues(alpha: 0.28),
                          blurRadius: 12,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : DesignConstants.glassShadow(isDark))
              : null,
        ),
        child: ClipPath(
          clipper: _clipper,
          child: backgroundGradient == null
              ? content
              : DecoratedBox(
                  decoration: ShapeDecoration(
                    gradient: backgroundGradient,
                    shape: _squircle,
                  ),
                  child: content,
                ),
        ),
      ),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: card,
      );
    }
    return card;
  }
}
