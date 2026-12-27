import 'package:material_ui/material_ui.dart';

/// Wraps the browser demo when shown inside the desktop iPhone bezel so the
/// Flutter canvas renders edge-to-edge behind the Dynamic Island and bottom
/// glass, with realistic iOS safe-area insets and a 1:1 status bar overlay
/// extracted from real iPhone screenshots.
class IosDemoFrameOverlay extends StatelessWidget {
  const IosDemoFrameOverlay({super.key, required this.child});

  /// Matches the iPhone Pro bezel cutout (402x874 pt, status bar 0..60 pt).
  static const double statusBarInsetTop = 59.0;
  static const double homeIndicatorInsetBottom = 24.0;
  static const double _statusBarHeight = 60.0;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const simulatedPadding = EdgeInsets.only(
      top: statusBarInsetTop,
      bottom: homeIndicatorInsetBottom,
    );
    final assetName = isDark
        ? 'status_bar_dark.png'
        : 'status_bar_light.png';
    final statusBarUrl = Uri.base.resolve(assetName).toString();

    return MediaQuery(
      data: media.copyWith(
        padding: simulatedPadding,
        viewPadding: simulatedPadding,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          child,
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: _statusBarHeight,
            child: IgnorePointer(
              child: Image.network(
                statusBarUrl,
                fit: BoxFit.fitWidth,
                alignment: Alignment.topCenter,
                filterQuality: FilterQuality.high,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
