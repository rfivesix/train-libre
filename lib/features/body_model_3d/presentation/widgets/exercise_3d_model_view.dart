import 'package:flutter_body_highlighter/flutter_body_highlighter.dart';

import '../../../../widgets/common/dual_body_highlighter.dart';

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../widgets/common/platform_adaptive_dropdown.dart';
import '../../data/body_3d_settings_service.dart';
import '../../data/body_3d_view_cache.dart';
import '../../domain/body_3d_settings.dart';
import '../body_model_settings_screen.dart';

/// Reusable, offline, transparent, finger-rotatable 3D body view backed by a
/// warm cached [WebViewController] from [Body3dViewCache].
///
/// When [showControls] is true (Recovery & Exercise Detail), two compact
/// buttons appear at the top right:
/// - **Pose / Animation dropdown** (uses [PlatformAdaptivePopupMenu]): lets
///   the user pick any static pose or switch back to the exercise animation
///   (when [motionUrl] is provided). Shows a spinner and is disabled while the
///   WebView or clip is loading.
/// - **Settings button**: opens [BodyModelSettingsScreen] ("Mein Körper").
class Exercise3dModelView extends StatefulWidget {
  const Exercise3dModelView({
    super.key,
    required this.settings,
    this.height = 320,
    this.motionUrl,
    this.recordKg,
    this.clipName,
    this.targetY,
    this.fallback,
    this.showClipUse = true,
    this.roles,
    this.customColors,
    this.overridePose,
    this.picking = false,
    this.targetSpanMeters,
    this.showControls = false,
  });

  final Body3dSettings settings;
  final double height;

  /// Optional relative clip URL (e.g. `./animations/clips/475-pull-up.json`).
  /// When provided, the figure loops this animation seamlessly ("GIF mode").
  final String? motionUrl;
  final double? recordKg;
  final String? clipName;

  /// Optional equipment setup name (`pullup_bar`, `rings`, `wall`, `dip_bars`,
  /// `low_bar`, or null) used to auto-calculate the ideal camera framing span.
  final double? targetY;
  final Widget? fallback;

  /// Whether clip animations light up the clip's own active muscles (`use=1`).
  final bool showClipUse;

  /// Optional role-based muscle highlights (`drives`, `assists`, `holds`)
  /// using `human-muscle-rig` structure IDs.
  final Map<String, List<String>>? roles;

  /// Optional direct RGB colour overrides (0..255) keyed by `human-muscle-rig`
  /// structure ID (used by Recovery Tracker).
  final Map<String, List<int>>? customColors;

  /// Optional pose override ignoring [settings.staticPose] (static mode only).
  final Body3dStaticPose? overridePose;

  /// Whether tapping a muscle selects/highlights it on the canvas.
  final bool picking;

  /// Optional absolute vertical framing height (metres) at the camera target.
  /// Defaults to ~2.12 m for static poses and ~2.65 m for clips.
  final double? targetSpanMeters;

  /// Whether to show the compact top-right Pose/Animation & Settings buttons.
  final bool showControls;

  @override
  State<Exercise3dModelView> createState() => _Exercise3dModelViewState();
}

class _Exercise3dModelViewState extends State<Exercise3dModelView> {
  static const _animationOptionId = '__animation__';
  static const _speedOptions = <double>[0.25, 0.5, 1.0, 1.5, 2.0];

  final Object _ownerToken = Object();
  WebViewController? _controller;
  bool _ready = false;
  bool _syncing = false;
  bool _pushInFlight = false;
  bool _pendingPush = false;
  bool _pendingForceReload = false;
  bool _useAnimation = true;
  bool _wasOwner = false;
  bool _showCentre = false;
  bool _paused = false;
  double _speed = 1.0;
  bool _recoveredOnce = false;
  String? _lastFramedKey;

  Body3dSex get _sex => widget.settings.sex;

  bool get _hasClip => widget.motionUrl != null;

  bool get _playingClip => _hasClip && _useAnimation;

  bool get _isBusy => !_ready || _syncing;

  String get _effectivePoseId =>
      (widget.overridePose ?? widget.settings.staticPose).id;

  String? get _clipKey => !_playingClip
      ? null
      : '${widget.motionUrl}|${widget.clipName ?? ''}|${widget.showClipUse}|${widget.settings.equipment.cacheKey}|${widget.recordKg}';

  @override
  void initState() {
    super.initState();
    _useAnimation = _hasClip;
    // Claim ownership before attaching the listener so we never call
    // setState() synchronously inside initState().
    Body3dViewCache.instance.claim(_sex, _ownerToken);
    _wasOwner = Body3dViewCache.instance.isOwner(_sex, _ownerToken);
    Body3dViewCache.instance.addListener(_onCacheChanged);
    unawaited(_attach());
  }

  @override
  void didUpdateWidget(covariant Exercise3dModelView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.motionUrl != widget.motionUrl) {
      _useAnimation = widget.motionUrl != null;
      _paused = false;
    }
    if (oldWidget.settings.sex != widget.settings.sex) {
      Body3dViewCache.instance.removeListener(_onCacheChanged);
      Body3dViewCache.instance.release(oldWidget.settings.sex, _ownerToken);
      Body3dViewCache.instance.claim(_sex, _ownerToken);
      Body3dViewCache.instance.addListener(_onCacheChanged);
      _lastFramedKey = null;
      _ready = false;
      _controller = null;
      _syncing = false;
      _pushInFlight = false;
      _pendingPush = false;
      _pendingForceReload = false;
      _wasOwner = false;
      _recoveredOnce = false;
      _failed = false;
      unawaited(_attach());
      return;
    }
    if (_ready && Body3dViewCache.instance.isOwner(_sex, _ownerToken)) {
      unawaited(_pushLiveState());
    }
  }

  @override
  void dispose() {
    Body3dViewCache.instance.removeListener(_onCacheChanged);
    final sex = _sex;
    final token = _ownerToken;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Body3dViewCache.instance.release(sex, token);
    });
    super.dispose();
  }

  void _safeSetState() {
    if (!mounted) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    } else {
      setState(() {});
    }
  }

  void _onCacheChanged() {
    if (!mounted) return;
    final nowOwner = Body3dViewCache.instance.isOwner(_sex, _ownerToken);
    final gainedOwnership = !_wasOwner && nowOwner;
    _wasOwner = nowOwner;
    final peeked = Body3dViewCache.instance.peek(_sex);
    if (nowOwner &&
        !Body3dViewCache.instance.isReady(_sex) &&
        peeked == null &&
        !_failed &&
        _ready) {
      // Cached WebView was invalidated (e.g. OS killed WebContent in background).
      _ready = false;
      _controller = null;
      _syncing = false;
      _pushInFlight = false;
      _pendingPush = false;
      _safeSetState();
      unawaited(_attach());
      return;
    }
    if (nowOwner && peeked != null && _controller == null) {
      _controller = peeked;
    }
    if (nowOwner && Body3dViewCache.instance.isReady(_sex)) {
      _controller = peeked;
      if (gainedOwnership && _ready) {
        _safeSetState();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            unawaited(_pushLiveState(forceClipReload: true));
          }
        });
        return;
      }
    }
    _safeSetState();
  }

  bool _failed = false;
  Future<void> _attach() async {
    final sex = _sex;
    if (WebViewPlatform.instance == null) {
      _failed = true;
      return;
    }
    try {
      await _connect();
    } catch (e) {
      debugPrint('3D unavailable: $e');
      if (mounted && sex == _sex) setState(() => _failed = true);
    }
  }

  Future<void> _connect() async {
    final sex = _sex;
    final cachedReady = Body3dViewCache.instance.isReady(_sex);
    final cachedController = Body3dViewCache.instance.peek(_sex);
    if (cachedReady && cachedController != null) {
      // Yield one frame so any previous owner unmounts its WebViewWidget first
      // and so we never call setState() synchronously inside initState().
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || sex != _sex) return;
      _controller = cachedController;
      _ready = true;
      _wasOwner = Body3dViewCache.instance.isOwner(_sex, _ownerToken);
      // Mount WebViewWidget in the active UIWindow BEFORE running async JS
      // (iOS WKWebView throttles setTimeout/rAF heavily while detached).
      _safeSetState();
      if (_wasOwner) {
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted || sex != _sex) return;
        await _pushLiveState(forceClipReload: true);
      }
      return;
    }

    final controller = await Body3dViewCache.instance.getOrCreate(
      widget.settings,
    );
    if (!mounted || sex != _sex) return;
    _controller = controller;
    _ready = Body3dViewCache.instance.isReady(_sex);
    _wasOwner = Body3dViewCache.instance.isOwner(_sex, _ownerToken);
    _safeSetState();
    if (_ready && _wasOwner) {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || sex != _sex) return;
      await _pushLiveState(forceClipReload: true);
    }
  }

  (double span, double targetY) _autoFraming(bool isClip) {
    final explicit = widget.motionUrl != null && !isClip
        ? null
        : widget.targetSpanMeters;
    if (!isClip) return (explicit ?? 2.30, 0.92);
    return (explicit ?? 2.35, widget.targetY ?? 0.88);
  }

  Future<void> _pushLiveState({bool forceClipReload = false}) async {
    final controller = _controller;
    if (controller == null ||
        !_ready ||
        _failed ||
        !Body3dViewCache.instance.isOwner(_sex, _ownerToken)) {
      return;
    }

    if (_pushInFlight) {
      _pendingPush = true;
      _pendingForceReload = _pendingForceReload || forceClipReload;
      return;
    }
    _pushInFlight = true;

    try {
      await _executePush(controller, forceClipReload: forceClipReload);
    } finally {
      _pushInFlight = false;
      if (_pendingPush && mounted) {
        final nextForce = _pendingForceReload;
        _pendingPush = false;
        _pendingForceReload = false;
        unawaited(_pushLiveState(forceClipReload: nextForce));
      }
    }
  }

  Future<void> _executePush(
    WebViewController controller, {
    required bool forceClipReload,
  }) async {
    final sex = _sex;
    final s = widget.settings;
    final clipKey = _clipKey;
    final needsClipLoad =
        clipKey != null &&
        (forceClipReload ||
            Body3dViewCache.instance.lastClipKey(_sex) != clipKey);
    if (clipKey == null) {
      Body3dViewCache.instance.setLastClipKey(_sex, null);
    } else if (needsClipLoad) {
      Body3dViewCache.instance.setLastClipKey(_sex, clipKey);
    }

    final isClip = clipKey != null;
    final (effectiveSpan, targetY) = _autoFraming(isClip);
    final frameKey =
        '${clipKey ?? _effectivePoseId}|${effectiveSpan.toStringAsFixed(2)}|${targetY.toStringAsFixed(2)}';
    final applyZoom = _lastFramedKey != frameKey;
    _lastFramedKey = frameKey;

    if (needsClipLoad && mounted) {
      setState(() => _syncing = true);
    }

    final payload = jsonEncode({
      'transparent': true,
      'picking': widget.picking,
      'centre': _showCentre,
      'playing': !_paused,
      'speed': _speed,
      'applyZoom': applyZoom,
      'targetSpanMeters': effectiveSpan,
      'targetY': targetY,
      'mode': s.viewMode.id,
      'opacity': s.xrayOpacity,
      'morphs': s.morphs.toJson(),
      'surface': s.skinEnabled,
      'dynamicSkin': true,
      'bodyFat': s.bodyFat,
      'skinOpacity': s.skinOpacity,
      'skinXrayOpacity': s.xrayOpacity,
      'isClip': isClip,
      'needsClipLoad': needsClipLoad,
      'motionUrl': widget.motionUrl,
      'clipName': widget.clipName,
      'showClipUse': widget.showClipUse,
      'equipment': {
        ...s.equipment.toViewerJson(),
        if (isClip && widget.recordKg != null) 'recordKg': widget.recordKg,
      },
      'pose': _effectivePoseId,
      'roles': isClip
          ? const <String, List<String>>{}
          : widget.roles ?? const <String, List<String>>{},
      'customColors': widget.customColors ?? const <String, List<int>>{},
    });

    try {
      final bridge = Body3dViewCache.instance.bridge(sex);
      if (bridge == null) return;
      await bridge.apply(payload);
      if (mounted && sex == _sex && controller == _controller) {
        _recoveredOnce = false;
      }
    } catch (e) {
      debugPrint('Exercise3dModelView state sync error: $e');
      if (!mounted ||
          sex != _sex ||
          controller != _controller ||
          !Body3dViewCache.instance.isOwner(sex, _ownerToken)) {
        return;
      }
      final alive = await Body3dViewCache.instance.checkAlive(sex);
      if (!mounted || sex != _sex) return;
      if (!alive && !_recoveredOnce) {
        _recoveredOnce = true;
        _ready = false;
        _controller = null;
        _syncing = false;
        _pushInFlight = false;
        _pendingPush = false;
        _safeSetState();
        unawaited(_attach());
        return;
      }
      if (isClip && clipKey == _clipKey) {
        Body3dViewCache.instance.setLastClipKey(sex, null);
        _useAnimation = false;
        _pendingPush = true;
      } else if (!isClip) {
        setState(() => _failed = true);
      }
    } finally {
      if (mounted && _syncing) {
        setState(() => _syncing = false);
      }
    }
  }

  Future<void> _onOptionSelected(String value) async {
    if (_isBusy) return;
    if (value == _animationOptionId) {
      setState(() {
        _useAnimation = true;
        _syncing = true;
      });
      await _pushLiveState();
      return;
    }

    final pose = Body3dStaticPose.fromId(value);
    setState(() {
      _useAnimation = false;
      _syncing = true;
    });
    final service = context.read<Body3dSettingsService?>();
    if (service != null) {
      await service.setStaticPose(pose);
    }
    await _pushLiveState();
  }

  Widget _buildOverlayControls(BuildContext context) {
    final theme = Theme.of(context);
    final isDe = Localizations.localeOf(context).languageCode == 'de';

    final selectedValue = _playingClip
        ? _animationOptionId
        : (widget.overridePose ?? widget.settings.staticPose).id;

    final items = <PlatformAdaptivePopupMenuItem<String>>[
      if (_hasClip)
        PlatformAdaptivePopupMenuItem<String>(
          value: _animationOptionId,
          label: isDe ? 'Übungsanimation' : 'Exercise animation',
          icon: LucideIcons.play,
        ),
      for (final (i, pose) in Body3dStaticPose.values.indexed)
        PlatformAdaptivePopupMenuItem<String>(
          value: pose.id,
          label: pose.labelFor(isGerman: isDe),
          showDividerAbove: _hasClip && i == 0,
        ),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Settings button ("Mein Körper")
        IconButton(
          tooltip: isDe ? 'Mein Körper' : 'My Body',
          visualDensity: VisualDensity.compact,
          onPressed: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const BodyModelSettingsScreen(),
              ),
            );
            if (!mounted) return;
            _lastFramedKey = null;
            await _pushLiveState(forceClipReload: true);
          },
          icon: Icon(
            LucideIcons.sliders_horizontal,
            size: 20,
            color: theme.colorScheme.onSurface,
          ),
        ),
        // Pose / Animation dropdown button (shows spinner & is disabled while loading)
        IgnorePointer(
          ignoring: _isBusy,
          child: PlatformAdaptivePopupMenu<String>(
            enabled: !_isBusy,
            selectedValue: selectedValue,
            items: items,
            onSelected: _onOptionSelected,
            icon: SizedBox(
              width: 36,
              height: 36,
              child: Center(
                child: _isBusy
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator.adaptive(
                          strokeWidth: 2,
                        ),
                      )
                    : Icon(
                        LucideIcons.biceps_flexed,
                        size: 20,
                        color: theme.colorScheme.onSurface,
                      ),
              ),
            ),
          ),
        ),
        if (_playingClip) ...[
          // Play / Pause button
          IconButton(
            tooltip: _paused
                ? (isDe ? 'Abspielen' : 'Play')
                : (isDe ? 'Pausieren' : 'Pause'),
            visualDensity: VisualDensity.compact,
            onPressed: _isBusy
                ? null
                : () {
                    setState(() => _paused = !_paused);
                    unawaited(_pushLiveState());
                  },
            icon: Icon(
              _paused ? LucideIcons.play : LucideIcons.pause,
              size: 20,
              color: theme.colorScheme.onSurface,
            ),
          ),
          // Speed dropdown
          IgnorePointer(
            ignoring: _isBusy,
            child: PlatformAdaptivePopupMenu<double>(
              enabled: !_isBusy,
              selectedValue: _speed,
              items: [
                for (final speed in _speedOptions)
                  PlatformAdaptivePopupMenuItem<double>(
                    value: speed,
                    label: '${speed == speed.roundToDouble() ? speed.toInt() : speed}×',
                  ),
              ],
              onSelected: (value) {
                setState(() => _speed = value);
                unawaited(_pushLiveState());
              },
              icon: SizedBox(
                width: 36,
                height: 36,
                child: Center(
                  child: Icon(
                    LucideIcons.gauge,
                    size: 20,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ],
        // Center of mass toggle (default OFF)
        IconButton(
          tooltip: isDe ? 'Schwerpunkt' : 'Center of mass',
          visualDensity: VisualDensity.compact,
          onPressed: _isBusy
              ? null
              : () {
                  setState(() => _showCentre = !_showCentre);
                  unawaited(_pushLiveState());
                },
          icon: Icon(
            _showCentre ? LucideIcons.locate_fixed : LucideIcons.locate_off,
            size: 20,
            color: _showCentre
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return widget.fallback ??
          DualBodyHighlighter(
            gender: _sex == Body3dSex.female
                ? BodyGender.female
                : BodyGender.male,
            frontHighlights: const [],
            backHighlights: const [],
            height: widget.height,
          );
    }
    final isOwner = Body3dViewCache.instance.isOwner(_sex, _ownerToken);
    final controller = _controller;

    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (isOwner && controller != null)
            WebViewWidget(
              controller: controller,
              gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                Factory<OneSequenceGestureRecognizer>(
                  EagerGestureRecognizer.new,
                ),
              },
            ),
          if (!_ready && !widget.showControls)
            const IgnorePointer(child: CircularProgressIndicator.adaptive()),
          if (widget.showControls)
            Positioned(top: 4, right: 4, child: _buildOverlayControls(context)),
        ],
      ),
    );
  }
}
