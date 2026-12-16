import 'package:figma_squircle/figma_squircle.dart';
import 'package:material_ui/material_ui.dart';

import '../../util/design_constants.dart';

/// Model for an item within the [GlassMenu].
class GlassMenuItem {
  /// The icon representing the menu item.
  final IconData icon;

  /// The text label for the menu item.
  final String label;

  /// Callback when the menu item is tapped.
  final VoidCallback onTap;

  GlassMenuItem({required this.icon, required this.label, required this.onTap});
}

/// A full-screen glass-styled menu overlay with animating items.
class GlassMenu extends StatefulWidget {
  /// The list of items to display in the menu.
  final List<GlassMenuItem> items;

  /// Callback triggered when the menu should be dismissed.
  final VoidCallback onDismiss;

  /// The optional title to display at the top of the menu.
  final String? title;

  /// The optional subtitle or description to display below the title.
  final String? subtitle;

  const GlassMenu({
    super.key,
    required this.items,
    required this.onDismiss,
    this.title,
    this.subtitle,
  });

  @override
  State<GlassMenu> createState() => _GlassMenuState();
}

class _GlassMenuState extends State<GlassMenu>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (_controller.isDismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: widget.onDismiss,
      child: Scaffold(
        backgroundColor: Colors.black.withValues(alpha: 0.4),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.title != null) ...[
                  Text(
                    widget.title!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: DesignConstants.spacingM),
                ],
                if (widget.subtitle != null) ...[
                  Text(
                    widget.subtitle!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: Colors.white70,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: DesignConstants.spacingXL),
                ],
                Wrap(
                  spacing: 24,
                  runSpacing: 24,
                  alignment: WrapAlignment.center,
                  children: List.generate(widget.items.length, (index) {
                    final item = widget.items[index];
                    // Reserve the last half of the timeline for the last
                    // item, even if the menu contains more than six entries.
                    final start =
                        index *
                        0.5 /
                        (widget.items.length - 1).clamp(5, double.infinity);
                    final progress = _controller.drive(
                      CurveTween(curve: Interval(start, start + 0.5)),
                    );
                    return ScaleTransition(
                      scale: progress.drive(
                        CurveTween(curve: Curves.easeOutBack),
                      ),
                      child: FadeTransition(
                        opacity: progress.drive(
                          CurveTween(curve: Curves.easeOut),
                        ),
                        child: Semantics(
                          button: true,
                          label: item.label,
                          excludeSemantics: true,
                          child: GestureDetector(
                            onTap: () {
                              item.onTap();
                              widget.onDismiss();
                            },
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildGlassIcon(item.icon),
                                const SizedBox(
                                  height: DesignConstants.spacingM,
                                ),
                                Text(
                                  item.label,
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassIcon(IconData icon) {
    final squircleRadius = SmoothBorderRadius(
      cornerRadius: 20,
      cornerSmoothing: 0.6,
    );
    final squircle = SmoothRectangleBorder(borderRadius: squircleRadius);
    final clipper = ShapeBorderClipper(shape: squircle);

    return ClipPath(
      clipper: clipper,
      child: Container(
        width: 76,
        height: 76,
        decoration: ShapeDecoration(
          color: Colors.white.withValues(alpha: 0.25),
          shape: squircle.copyWith(
            side: BorderSide(
              color: Colors.white.withValues(alpha: 0.3),
              width: 0.5,
            ),
          ),
          shadows: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.5),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Icon(icon, size: 34, color: Colors.white),
      ),
    );
  }
}
