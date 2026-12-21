import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../../generated/app_localizations.dart';
import '../../../services/ai_service.dart';
import '../../../services/haptic_feedback_service.dart';
import '../../../services/telemetry/telemetry_service.dart';
import 'meal_analysis_morph_route.dart';
import 'widgets/ai_neural_cloud_orb_widget.dart';

/// Stages the capture screen walks through while a meal is being analysed.
///
/// Deliberately coarse: these are the moments where the wait actually changes
/// character, not a progress bar. There is no way to know how far along a
/// provider request is, and inventing a percentage would be a lie.
enum MealAnalysisPhase { preparing, analyzing, matching, repairing, failed }

/// Drives [MealAnalysisScreen] from the capture screen.
class MealAnalysisController extends ValueNotifier<MealAnalysisPhase> {
  MealAnalysisController() : super(MealAnalysisPhase.preparing);

  final _orbAnchor = GlobalKey();
  bool _contracting = false;
  Rect? get orbBounds =>
      MealAnalysisMorphRoute.measureRect(_orbAnchor.currentContext);

  /// Whether the cloud orb has morphed from the calm circle into the undulating cloud.
  final ValueNotifier<bool> isCloudMorphed = ValueNotifier<bool>(false);

  /// Whether analysis finished and is revealing the review screen (hides orb & UI).
  final ValueNotifier<bool> isFinished = ValueNotifier<bool>(false);

  /// Contracts the cloud back into the circle and rests in the circle state.
  Future<void> contractToCircle({bool reduceMotion = false}) async {
    _contracting = true;
    isCloudMorphed.value = false;
    if (!reduceMotion) {
      // 620 ms contraction followed by a short rest.
      await Future<void>.delayed(const Duration(milliseconds: 700));
    }
  }
}

/// Immersive blocking screen shown while a meal is being analysed.
///
/// Features an organic, hardware-accelerated **Living Cloud Orb** animation
/// with dynamic multi-harmonic undulations and butter-smooth ripple transitions.
/// Adapts seamlessly between Dark and Light mode.
///
/// Core invariants:
/// * It blocks: The user cannot edit inputs underneath while a request is in flight.
/// * Indeterminate motion: No fake percentages.
/// * Escape hatch: Can be cancelled anytime via [onCancel].
class MealAnalysisScreen extends StatefulWidget {
  final MealAnalysisController controller;
  final File? previewImage;
  final String? activeModelName;
  final VoidCallback? onCancel;

  const MealAnalysisScreen({
    super.key,
    required this.controller,
    this.previewImage,
    this.activeModelName,
    this.onCancel,
  });

  /// Opens the screen via [MealAnalysisMorphRoute] with button-to-cloud ascending morph.
  static Route<void> route({
    required MealAnalysisController controller,
    File? previewImage,
    String? activeModelName,
    VoidCallback? onCancel,
    BuildContext? sourceContext,
    Rect? sourceRect,
    String? sourceLabel,
    bool reduceMotion = false,
  }) {
    return MealAnalysisMorphRoute<void>(
      sourceContext: sourceContext,
      sourceRect: sourceRect,
      sourceLabel: sourceLabel,
      targetKey: controller._orbAnchor,
      duration: reduceMotion ? Duration.zero : null,
      builder: (_) => MealAnalysisScreen(
        controller: controller,
        previewImage: previewImage,
        activeModelName: activeModelName,
        onCancel: onCancel,
      ),
    );
  }

  @override
  State<MealAnalysisScreen> createState() => _MealAnalysisScreenState();
}

class _MealAnalysisScreenState extends State<MealAnalysisScreen> {
  final GlobalKey<AiNeuralCloudOrbWidgetState> _orbKey =
      GlobalKey<AiNeuralCloudOrbWidgetState>();

  bool _isTransitionComplete = false;
  Animation<double>? _routeAnimation;
  Timer? _cloudMorphTimer;
  Timer? _slowTimer;
  bool _showSlowHint = false;
  String? _activeModelName;

  @override
  void initState() {
    super.initState();
    unawaited(
      TelemetryService.instance.trackScreenView(
        screenName: ScreenName.mealAnalysis,
      ),
    );
    _slowTimer = Timer(const Duration(seconds: 15), () {
      if (mounted) setState(() => _showSlowHint = true);
    });
    widget.controller.addListener(_onPhaseChanged);
    _activeModelName = widget.activeModelName;
    if (_activeModelName == null) {
      _loadActiveModelName();
    }
  }

  Future<void> _loadActiveModelName() async {
    try {
      final name = await AiService.instance.getActiveModelDisplayName();
      if (mounted) {
        setState(() => _activeModelName = name);
      }
    } catch (_) {}
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    final anim = route is MealAnalysisMorphRoute
        ? route.flightAnimation
        : route?.animation;
    if (anim != null && anim != _routeAnimation) {
      _routeAnimation?.removeStatusListener(_onRouteStatus);
      _routeAnimation = anim;
      if (anim.isCompleted) {
        _onTransitionComplete();
      } else {
        anim.addStatusListener(_onRouteStatus);
      }
    }
  }

  void _onRouteStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _onTransitionComplete();
    }
  }

  void _onTransitionComplete() {
    if (_isTransitionComplete || !mounted) return;
    setState(() => _isTransitionComplete = true);

    if (MediaQuery.disableAnimationsOf(context) ||
        widget.controller._contracting) {
      return;
    }
    // Pause in calm circle for 320ms, then warp to cloud!
    _cloudMorphTimer?.cancel();
    _cloudMorphTimer = Timer(const Duration(milliseconds: 320), () {
      if (mounted &&
          !widget.controller._contracting &&
          !widget.controller.isFinished.value) {
        widget.controller.isCloudMorphed.value = true;
        HapticFeedbackService.instance.selectionFeedback();
      }
    });
  }

  @override
  void dispose() {
    _cloudMorphTimer?.cancel();
    _slowTimer?.cancel();
    _routeAnimation?.removeStatusListener(_onRouteStatus);
    widget.controller.removeListener(_onPhaseChanged);
    super.dispose();
  }

  void _onPhaseChanged() {
    if (!mounted) return;
    HapticFeedbackService.instance.selectionFeedback();
    _orbKey.currentState?.triggerRipple();
  }

  String _statusLabel(AppLocalizations l10n, MealAnalysisPhase phase) {
    return switch (phase) {
      MealAnalysisPhase.preparing => l10n.mealAnalysisPreparing,
      MealAnalysisPhase.analyzing => l10n.mealAnalysisAnalyzing,
      MealAnalysisPhase.matching => l10n.mealAnalysisMatching,
      MealAnalysisPhase.repairing => l10n.mealAnalysisRepairing,
      MealAnalysisPhase.failed => l10n.mealAnalysisFailed,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final orbSize = (screenWidth * 0.78).clamp(260.0, 360.0);

    final textColor = isDark ? Colors.white : const Color(0xFF09090B);
    final cancelColor = isDark
        ? const Color(0xFFFF453A)
        : const Color(0xFFDC2626);

    return PopScope(
      // Leaving is offered explicitly below rather than by a back swipe, so a
      // half-finished request cannot be left behind by accident.
      canPop: false,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          _orbKey.currentState?.incrementCharge();
        },
        child: Scaffold(
          backgroundColor: isDark ? Colors.black : Colors.white,
          body: Stack(
            fit: StackFit.expand,
            children: [
              // 1. Atmosphere or Frosted Captured Backdrop
              if (widget.previewImage != null) ...[
                Positioned.fill(
                  child: Image.file(widget.previewImage!, fit: BoxFit.cover),
                ),
                Positioned.fill(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                    child: Container(
                      color: isDark
                          ? const Color(0xE607090E)
                          : const Color(0xE6F8FAFC),
                    ),
                  ),
                ),
              ] else ...[
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.center,
                        radius: 0.95,
                        colors: isDark
                            ? const [
                                Color(0xFF090C06),
                                Color(0xFF05070A),
                                Colors.black,
                              ]
                            : const [
                                Color(0xFFF7FEE7),
                                Color(0xFFF8FAFC),
                                Colors.white,
                              ],
                        stops: const [0.0, 0.55, 1.0],
                      ),
                    ),
                  ),
                ),
              ],

              // 2. Living Cloud Orb & Minimal Status
              SafeArea(
                child: ValueListenableBuilder<bool>(
                  valueListenable: widget.controller.isFinished,
                  builder: (context, isFinished, _) {
                    final showContent = _isTransitionComplete && !isFinished;
                    return AnimatedOpacity(
                      opacity: showContent ? 1.0 : 0.0,
                      duration:
                          showContent || MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 180),
                      child: Column(
                        children: [
                          // Top Model Indicator
                          if (_activeModelName != null &&
                              _activeModelName!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.08)
                                      : Colors.black.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.12)
                                        : Colors.black.withValues(alpha: 0.08),
                                    width: 0.5,
                                  ),
                                ),
                                child: Text(
                                  _activeModelName!,
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 12,
                                    color: isDark
                                        ? const Color(0xFFE4E4E7)
                                        : const Color(0xFF3F3F46),
                                    letterSpacing: 0.1,
                                  ),
                                ),
                              ),
                            ),

                          if (_showSlowHint)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(32, 12, 32, 0),
                              child: Text(
                                l10n.aiFailureSlowHint,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: textColor.withValues(alpha: 0.7),
                                ),
                              ),
                            ),

                          const Spacer(flex: 3),

                          // Center Living Cloud Orb
                          SizedBox.square(
                            key: widget.controller._orbAnchor,
                            dimension: orbSize,
                            child: showContent
                                ? ValueListenableBuilder<bool>(
                                    valueListenable:
                                        widget.controller.isCloudMorphed,
                                    builder: (context, isMorphed, _) {
                                      return AiNeuralCloudOrbWidget(
                                        key: _orbKey,
                                        size: orbSize,
                                        morph: isMorphed ? 1.0 : 0.0,
                                        showAmbientGlow: true,
                                      );
                                    },
                                  )
                                : null,
                          ),

                          const Spacer(flex: 2),

                          // Clean Status Text
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: ValueListenableBuilder<MealAnalysisPhase>(
                              valueListenable: widget.controller,
                              builder: (context, phase, _) {
                                return AnimatedSwitcher(
                                  duration:
                                      MediaQuery.disableAnimationsOf(context)
                                      ? Duration.zero
                                      : const Duration(milliseconds: 320),
                                  transitionBuilder: (child, animation) {
                                    return FadeTransition(
                                      opacity: animation,
                                      child: SlideTransition(
                                        position:
                                            Tween<Offset>(
                                              begin: const Offset(0.0, 0.12),
                                              end: Offset.zero,
                                            ).animate(
                                              animation.drive(
                                                CurveTween(
                                                  curve: Curves.easeOutCubic,
                                                ),
                                              ),
                                            ),
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: Text(
                                    _statusLabel(l10n, phase),
                                    key: ValueKey(phase),
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                      color: textColor,
                                      letterSpacing: 0.2,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                );
                              },
                            ),
                          ),

                          const Spacer(flex: 3),

                          // Cancel / Abbrechen Button in Red
                          if (widget.onCancel != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 20),
                              child: TextButton(
                                onPressed: widget.onCancel,
                                style: TextButton.styleFrom(
                                  foregroundColor: cancelColor,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: Text(
                                  l10n.cancel,
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                    color: cancelColor,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
