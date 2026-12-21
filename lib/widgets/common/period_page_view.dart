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
    this.waitForPageReady = false,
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
  final bool waitForPageReady;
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
  int _currentIndex = _origin;
  int? _pending;
  final _ready = <int>{};
  final _keys = <int, GlobalKey>{};
  late PageController _controller;
  final _scrollCoordinator = _PeriodScrollCoordinator();
  Widget? _visibleLayer;
  Widget? _heldLayer;
  PageController? _heldController;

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
    _heldController?.dispose();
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

  int _indexOf(DateTime date) {
    final start = _block.getBounds(_base, DateTime(2020)).start;
    final target = _block.getBounds(date, DateTime(2020)).start;
    final days = DateTime.utc(
      target.year,
      target.month,
      target.day,
    ).difference(DateTime.utc(start.year, start.month, start.day)).inDays;
    final offset = switch (_block) {
      TimeframeBlock.day => days,
      TimeframeBlock.week => days ~/ 7,
      TimeframeBlock.month =>
        (target.year - start.year) * 12 + target.month - start.month,
      _ => 0,
    };
    return _origin + offset;
  }

  void _select(DateTime date, TimeframeBlock block) {
    if (block == _block) {
      final target = _indexOf(date);
      if (target == _currentIndex) {
        if (_pending != null) setState(() => _pending = null);
        return;
      }
      setState(() => _pending = target);
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _showWhenReady(target),
      );
      return;
    }
    final oldController = _controller;
    if (widget.waitForPageReady && _heldLayer == null) {
      _heldLayer = _visibleLayer;
      _heldController = oldController;
    } else {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => oldController.dispose(),
      );
    }
    setState(() {
      _controller = PageController(initialPage: _origin, keepPage: false);
      _base = date;
      _current = date;
      _block = block;
      _currentIndex = _origin;
      _pending = null;
      _ready.clear();
      _keys.clear();
      _generation++;
      _scrollCoordinator.currentPage = _origin;
    });
  }

  void _showWhenReady(int index) {
    if (!mounted ||
        _pending != index ||
        !_ready.contains(index) ||
        !_controller.hasClients) {
      return;
    }
    final distance = (index - _currentIndex).abs();
    _pending = null;
    if (distance == 1) {
      _controller.animateToPage(
        index,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeInOut,
      );
    } else {
      _controller.jumpToPage(index);
    }
    setState(() {});
  }

  Widget _page(BuildContext context, int index) {
    final generation = _generation;
    return _PeriodScrollPage(
      key: _keys.putIfAbsent(index, GlobalKey.new),
      index: index,
      coordinator: _scrollCoordinator,
      onReady: () {
        if (!mounted || generation != _generation) return;
        _ready.add(index);
        if (_heldLayer != null && index == _currentIndex) {
          final controller = _heldController;
          setState(() {
            _heldLayer = null;
            _heldController = null;
          });
          if (controller != null) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => controller.dispose(),
            );
          }
        }
        _showWhenReady(index);
      },
      onDisposed: () {
        if (generation == _generation) _ready.remove(index);
      },
      child: widget.builder(
        context,
        _dateAt(index - _origin),
        _block,
        index == _origin,
        _select,
      ),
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
        if (widget.waitForPageReady &&
            index != _currentIndex &&
            _pending == null &&
            !_ready.contains(index)) {
          final previous = _currentIndex;
          setState(() => _pending = index);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || _pending != index || !_controller.hasClients) {
              return;
            }
            _controller.jumpToPage(previous);
            _showWhenReady(index);
          });
          return;
        }
        if (_pending != null) return;
        _currentIndex = index;
        _scrollCoordinator.currentPage = index;
        setState(() => _current = _dateAt(index - _origin));
      },
      itemBuilder: _page,
    );
    final pending = _pending;
    final layer = Positioned.fill(
      key: ValueKey('period-layer-$_generation'),
      child: Offstage(offstage: _heldLayer != null, child: pages),
    );
    _visibleLayer = layer;
    final content = Stack(
      children: [
        ?_heldLayer,
        layer,
        if (pending != null && (pending - _currentIndex).abs() > 1)
          Positioned.fill(
            child: Offstage(offstage: true, child: _page(context, pending)),
          ),
      ],
    );
    return widget.shellBuilder?.call(
          context,
          _current,
          _block,
          _select,
          content,
        ) ??
        content;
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

/// Marks a lazily prepared period as ready for a manual transition.
class PeriodPageReady extends InheritedWidget {
  const PeriodPageReady({
    super.key,
    required this.onReady,
    required super.child,
  });
  final VoidCallback onReady;
  static void report(BuildContext context) {
    final marker = context
        .dependOnInheritedWidgetOfExactType<PeriodPageReady>();
    if (marker == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => marker.onReady());
  }

  @override
  bool updateShouldNotify(PeriodPageReady oldWidget) =>
      onReady != oldWidget.onReady;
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
    this.onReady,
    this.onDisposed,
  });
  final VoidCallback? onReady;
  final VoidCallback? onDisposed;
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
    widget.onDisposed?.call();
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
        child: widget.onReady == null
            ? RepaintBoundary(child: widget.child)
            : PeriodPageReady(
                onReady: widget.onReady!,
                child: RepaintBoundary(child: widget.child),
              ),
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
    this.waitForPageReady = false,
  });
  final bool waitForPageReady;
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
  int? _pending;
  final _ready = <int>{};
  final _keys = <int, GlobalKey>{};
  final _scrollCoordinator = _PeriodScrollCoordinator();
  Widget? _visibleLayer;
  Widget? _heldLayer;
  PageController? _heldController;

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
    if (widget.block != oldWidget.block) {
      final oldController = _controller;
      if (widget.waitForPageReady && _heldLayer == null) {
        _heldLayer = _visibleLayer;
        _heldController = oldController;
      } else {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => oldController.dispose(),
        );
      }
      _sequence = sequence;
      _current = index;
      _pending = null;
      _ready.clear();
      _keys.clear();
      _scrollCoordinator.currentPage = index;
      _controller = PageController(initialPage: index, keepPage: false);
      _generation++;
    } else if (index != _current) {
      _pending = index;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _showWhenReady(index),
      );
    } else {
      _pending = null;
    }
  }

  void _showWhenReady(int index) {
    if (!mounted ||
        _pending != index ||
        !_ready.contains(index) ||
        !_controller.hasClients) {
      return;
    }
    final distance = (index - _current).abs();
    _pending = null;
    if (distance == 1) {
      _controller.animateToPage(
        index,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeInOut,
      );
    } else {
      _controller.jumpToPage(index);
    }
    setState(() {});
  }

  Widget _page(BuildContext context, int index) {
    final generation = _generation;
    return _PeriodScrollPage(
      key: _keys.putIfAbsent(index, GlobalKey.new),
      index: index,
      coordinator: _scrollCoordinator,
      onReady: () {
        if (!mounted || generation != _generation) return;
        _ready.add(index);
        if (_heldLayer != null && index == _current) {
          final controller = _heldController;
          setState(() {
            _heldLayer = null;
            _heldController = null;
          });
          if (controller != null) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => controller.dispose(),
            );
          }
        }
        _showWhenReady(index);
      },
      onDisposed: () {
        if (generation == _generation) _ready.remove(index);
      },
      child: widget.builder(context, _sequence.at(index)),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _heldController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = PageView.builder(
      key: ValueKey(_generation),
      controller: _controller,
      physics: widget.block == TimeframeBlock.maxBlock
          ? const NeverScrollableScrollPhysics()
          : null,
      allowImplicitScrolling: widget.block != TimeframeBlock.maxBlock,
      itemCount: CalendarPeriodSequence.currentIndex + 1,
      onPageChanged: (index) {
        if (widget.waitForPageReady &&
            index != _current &&
            _pending == null &&
            !_ready.contains(index)) {
          final previous = _current;
          setState(() => _pending = index);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || _pending != index || !_controller.hasClients) {
              return;
            }
            _controller.jumpToPage(previous);
            _showWhenReady(index);
          });
          return;
        }
        if (_pending != null) return;
        _current = index;
        _scrollCoordinator.currentPage = index;
        widget.onChanged(_sequence.at(index));
      },
      itemBuilder: _page,
    );
    final pending = _pending;
    final layer = Positioned.fill(
      key: ValueKey('calendar-period-layer-$_generation'),
      child: Offstage(offstage: _heldLayer != null, child: pages),
    );
    _visibleLayer = layer;
    return Stack(
      children: [
        ?_heldLayer,
        layer,
        if (pending != null && (pending - _current).abs() > 1)
          Positioned.fill(
            child: Offstage(offstage: true, child: _page(context, pending)),
          ),
      ],
    );
  }
}
