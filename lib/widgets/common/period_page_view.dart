import 'package:material_ui/material_ui.dart';

import '../../features/statistics/domain/timeframe_block.dart';
import '../../features/statistics/domain/calendar_period_sequence.dart';

/// Displays independent, adjacent calendar periods as horizontally paged views.
class PeriodPageView extends StatefulWidget {
  const PeriodPageView({
    super.key,
    required this.initialDate,
    required this.initialBlock,
    required this.builder,
    this.shellBuilder,
  });

  final Widget Function(
    BuildContext,
    DateTime,
    TimeframeBlock,
    void Function(DateTime, TimeframeBlock),
    Widget,
  )?
  shellBuilder;
  final DateTime initialDate;
  final TimeframeBlock initialBlock;
  final Widget Function(
    BuildContext,
    DateTime,
    TimeframeBlock,
    bool,
    void Function(DateTime, TimeframeBlock),
  )
  builder;

  @override
  State<PeriodPageView> createState() => _PeriodPageViewState();
}

class _PeriodPageViewState extends State<PeriodPageView> {
  static const _origin = 10000;
  late DateTime _base;
  late DateTime _current;
  late TimeframeBlock _block;
  int _generation = 0;
  late PageController _controller;
  final _scrollCoordinator = _PeriodScrollCoordinator();

  @override
  void initState() {
    super.initState();
    _base = widget.initialDate;
    _current = _base;
    _block = widget.initialBlock;
    _controller = PageController(initialPage: _origin, keepPage: false);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  DateTime _dateAt(int offset) => switch (_block) {
    TimeframeBlock.day => DateTime(_base.year, _base.month, _base.day + offset),
    TimeframeBlock.week => DateTime(
      _base.year,
      _base.month,
      _base.day + 7 * offset,
    ),
    TimeframeBlock.month => DateTime(_base.year, _base.month + offset, 1),
    _ => throw StateError('Unsupported period'),
  };

  int get _lastPage {
    final now = DateTime.now();
    final baseStart = _block.getBounds(_base, DateTime(2020)).start;
    final nowStart = _block.getBounds(now, DateTime(2020)).start;
    final days = DateTime.utc(nowStart.year, nowStart.month, nowStart.day)
        .difference(
          DateTime.utc(baseStart.year, baseStart.month, baseStart.day),
        )
        .inDays;
    final offset = switch (_block) {
      TimeframeBlock.day => days,
      TimeframeBlock.week => days ~/ 7,
      TimeframeBlock.month =>
        (now.year - _base.year) * 12 + now.month - _base.month,
      _ => 0,
    };
    return _origin + (offset < 0 ? 0 : offset);
  }

  void _select(DateTime date, TimeframeBlock block) {
    final oldController = _controller;
    setState(() {
      _controller = PageController(initialPage: _origin, keepPage: false);
      _base = date;
      _current = date;
      _block = block;
      _generation++;
      _scrollCoordinator.currentPage = _origin;
    });
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => oldController.dispose(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = PageView.builder(
      key: ValueKey(_generation),
      controller: _controller,
      allowImplicitScrolling: true,
      itemCount: _lastPage + 1,
      onPageChanged: (index) {
        _scrollCoordinator.currentPage = index;
        setState(() => _current = _dateAt(index - _origin));
      },
      itemBuilder: (context, index) => _PeriodScrollPage(
        key: ValueKey(index),
        index: index,
        coordinator: _scrollCoordinator,
        child: widget.builder(
          context,
          _dateAt(index - _origin),
          _block,
          index == _origin,
          _select,
        ),
      ),
    );
    return widget.shellBuilder?.call(
          context,
          _current,
          _block,
          _select,
          pages,
        ) ??
        pages;
  }
}

/// Supplies an independent vertical controller for each page in a period view.
class PeriodScrollController extends InheritedWidget {
  const PeriodScrollController({
    super.key,
    required this.controller,
    required super.child,
  });
  final ScrollController controller;

  static ScrollController? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<PeriodScrollController>()
      ?.controller;

  @override
  bool updateShouldNotify(PeriodScrollController oldWidget) =>
      controller != oldWidget.controller;
}

class _PeriodScrollCoordinator {
  int currentPage = 10000;
  double offset = 0;
  bool syncing = false;
  final controllers = <int, ScrollController>{};

  void update(int source, double value) {
    if (source != currentPage) return;
    offset = value < 0 ? 0 : value;
    for (final entry in controllers.entries) {
      if (entry.key != source) sync(entry.value);
    }
  }

  void sync(ScrollController controller) {
    if (!controller.hasClients || !controller.position.hasContentDimensions) {
      return;
    }
    final position = controller.position;
    final target = offset.clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if ((position.pixels - target).abs() > 0.5) {
      syncing = true;
      controller.jumpTo(target);
      syncing = false;
    }
  }
}

class _PeriodScrollPage extends StatefulWidget {
  const _PeriodScrollPage({
    super.key,
    required this.index,
    required this.coordinator,
    required this.child,
  });
  final int index;
  final _PeriodScrollCoordinator coordinator;
  final Widget child;
  @override
  State<_PeriodScrollPage> createState() => _PeriodScrollPageState();
}

class _PeriodScrollPageState extends State<_PeriodScrollPage> {
  late final ScrollController _controller;
  bool _userScrolling = false;

  @override
  void initState() {
    super.initState();
    _controller = ScrollController(
      initialScrollOffset: widget.coordinator.offset,
      keepScrollOffset: false,
    );
    widget.coordinator.controllers[widget.index] = _controller;
  }

  @override
  void dispose() {
    if (identical(widget.coordinator.controllers[widget.index], _controller)) {
      widget.coordinator.controllers.remove(widget.index);
    }
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PeriodScrollController(
    controller: _controller,
    child: NotificationListener<ScrollMetricsNotification>(
      onNotification: (notification) {
        if (notification.depth == 0 &&
            notification.metrics.axis == Axis.vertical) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && !_userScrolling) {
              widget.coordinator.sync(_controller);
            }
          });
        }
        return false;
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.depth != 0 ||
              notification.metrics.axis != Axis.vertical) {
            return false;
          }
          if (widget.coordinator.syncing) return false;
          if (notification is ScrollStartNotification) {
            _userScrolling = true;
          }
          if (notification is ScrollUpdateNotification && _userScrolling) {
            widget.coordinator.update(
              widget.index,
              notification.metrics.pixels,
            );
          }
          if (notification is ScrollEndNotification) _userScrolling = false;
          return false;
        },
        child: RepaintBoundary(child: widget.child),
      ),
    ),
  );
}

/// Pages through fixed calendar periods with one current rolling window.
class CalendarPeriodPageView extends StatefulWidget {
  const CalendarPeriodPageView({
    super.key,
    required this.block,
    required this.selection,
    required this.onChanged,
    required this.builder,
  });
  final TimeframeBlock block;
  final CalendarPeriodSelection selection;
  final ValueChanged<CalendarPeriodSelection> onChanged;
  final Widget Function(BuildContext, CalendarPeriodSelection) builder;

  @override
  State<CalendarPeriodPageView> createState() => _CalendarPeriodPageViewState();
}

class _CalendarPeriodPageViewState extends State<CalendarPeriodPageView> {
  late CalendarPeriodSequence _sequence;
  late PageController _controller;
  late int _current;
  int _generation = 0;
  final _scrollCoordinator = _PeriodScrollCoordinator();

  @override
  void initState() {
    super.initState();
    _sequence = CalendarPeriodSequence(
      block: widget.block,
      now: DateTime.now(),
    );
    _current = _sequence.indexOf(widget.selection);
    _scrollCoordinator.currentPage = _current;
    _controller = PageController(initialPage: _current, keepPage: false);
  }

  @override
  void didUpdateWidget(CalendarPeriodPageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final sequence = CalendarPeriodSequence(
      block: widget.block,
      now: DateTime.now(),
    );
    final index = sequence.indexOf(widget.selection);
    if (widget.block != oldWidget.block || index != _current) {
      final oldController = _controller;
      _sequence = sequence;
      _current = index;
      _scrollCoordinator.currentPage = index;
      _controller = PageController(initialPage: index, keepPage: false);
      _generation++;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => oldController.dispose(),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PageView.builder(
    key: ValueKey(_generation),
    controller: _controller,
    physics: widget.block == TimeframeBlock.maxBlock
        ? const NeverScrollableScrollPhysics()
        : null,
    allowImplicitScrolling: widget.block != TimeframeBlock.maxBlock,
    itemCount: CalendarPeriodSequence.currentIndex + 1,
    onPageChanged: (index) {
      _current = index;
      _scrollCoordinator.currentPage = index;
      widget.onChanged(_sequence.at(index));
    },
    itemBuilder: (context, index) => _PeriodScrollPage(
      key: ValueKey(index),
      index: index,
      coordinator: _scrollCoordinator,
      child: widget.builder(context, _sequence.at(index)),
    ),
  );
}
