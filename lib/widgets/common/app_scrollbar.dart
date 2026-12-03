import 'package:cupertino_ui/cupertino_ui.dart';

/// A scroll indicator that appears while scrolling and fades away afterward.
class AppScrollbar extends StatefulWidget {
  const AppScrollbar({super.key, required this.builder, this.controller});

  final ScrollController? controller;
  final Widget Function(BuildContext context, ScrollController controller)
  builder;

  @override
  State<AppScrollbar> createState() => _AppScrollbarState();
}

class _AppScrollbarState extends State<AppScrollbar> {
  final ScrollController _ownedController = ScrollController();

  @override
  void dispose() {
    _ownedController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller ?? _ownedController;
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: CupertinoScrollbar(
        controller: controller,
        thumbVisibility: false,
        thickness: 4,
        thicknessWhileDragging: 8,
        mainAxisMargin: 0,
        child: widget.builder(context, controller),
      ),
    );
  }
}
