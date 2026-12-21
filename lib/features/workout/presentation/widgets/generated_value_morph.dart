import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../diary/presentation/widgets/ai_neural_cloud_orb_widget.dart';

// Mirrors the calm core in AiNeuralCloudOrbWidget's painter: 62 logical
// units in a 280-unit canvas. Keeping this shared conversion explicit makes
// the pixel circle and the cloud's collapsed circle the same physical shape.
const _cloudSize = 48.0;
const _cloudRestingRadius = 62.0 / 280.0 * _cloudSize;

// TextPainter's glyph box and InputDecorator's editable baseline differ by a
// single logical pixel in the live workout row. Align the moving glyph to the
// real field, not merely to its enclosing Stack, so the final hand-off has no
// down-right jump.
const _inputGlyphAlignmentOffset = Offset(-1, -1);

/// Turns an old generated number into an AI cloud and back into the new value.
///
/// This intentionally does not use blur, fade-outs, or two overlapping text
/// widgets. It rasterises visible glyph pixels, moves those exact pixels into
/// a compact theme-contrast circle, lets the existing cloud grow from that circle, and
/// reverses the same route for the incoming value.
class GeneratedValueMorph extends StatefulWidget {
  final String? suggestionKey;
  final String value;
  final Color accentColor;
  final Color restingColor;
  final TextStyle morphTextStyle;
  final Widget Function(Color textColor) childBuilder;

  const GeneratedValueMorph({
    super.key,
    required this.suggestionKey,
    required this.value,
    required this.accentColor,
    required this.restingColor,
    required this.morphTextStyle,
    required this.childBuilder,
  });

  @override
  State<GeneratedValueMorph> createState() => _GeneratedValueMorphState();
}

class _GeneratedValueMorphState extends State<GeneratedValueMorph>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  _PixelField? _outgoingPixels;
  _PixelField? _incomingPixels;
  bool? _reduceMotion;

  bool get _isGenerated => widget.suggestionKey != null;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 760),
          value: 1,
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) _releasePixels();
        });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final initial = _reduceMotion == null;
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion!) {
      _controller.value = 1;
    } else if (initial && _isGenerated) {
      _startMorph('');
    }
  }

  @override
  void didUpdateWidget(GeneratedValueMorph oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isGenerated || _reduceMotion!) {
      if (!_controller.isCompleted) _controller.value = 1;
    } else if (oldWidget.suggestionKey != widget.suggestionKey) {
      _startMorph(oldWidget.value);
    }
  }

  void _startMorph(String outgoing) {
    _releasePixels();
    final scale = MediaQuery.devicePixelRatioOf(context).ceil().clamp(1, 4);
    final textScaler = MediaQuery.textScalerOf(context);
    _outgoingPixels = _PixelField.fromText(
      outgoing,
      widget.morphTextStyle,
      scale,
      textScaler,
    );
    _incomingPixels = _PixelField.fromText(
      widget.value,
      widget.morphTextStyle,
      scale,
      textScaler,
    );
    if (_incomingPixels == null) {
      _controller.value = 1;
      _releasePixels();
      return;
    }
    // With no previous number, start at the shared circle instead of leaving
    // the field blank throughout the outgoing phase.
    _controller.forward(from: _outgoingPixels == null ? 0.28 : 0);
  }

  void _releasePixels() {
    _outgoingPixels?.dispose();
    _incomingPixels?.dispose();
    _outgoingPixels = null;
    _incomingPixels = null;
  }

  @override
  void dispose() {
    _releasePixels();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      // The field is hidden while the pixels move. Keep its element and
      // focus node mounted without rebuilding the input on every tick.
      child: widget.childBuilder(widget.restingColor),
      builder: (context, field) {
        final timeline = _controller.value;
        // Number -> theme-contrast circle, circle -> cloud, cloud -> circle, circle
        // -> number. The circle windows overlap so every transition has a
        // real shared shape rather than an opacity cut.
        final outgoingProgress = Curves.easeInOutCubic.transform(
          (timeline / 0.30).clamp(0.0, 1.0),
        );
        final incomingProgress = Curves.easeInOutCubic.transform(
          ((timeline - 0.70) / 0.30).clamp(0.0, 1.0),
        );
        final cloudMorph = timeline < 0.44
            ? Curves.easeInOutCubic.transform(
                ((timeline - 0.28) / 0.16).clamp(0.0, 1.0),
              )
            : timeline > 0.56
            ? 1 -
                  Curves.easeInOutCubic.transform(
                    ((timeline - 0.56) / 0.16).clamp(0.0, 1.0),
                  )
            : 1.0;
        final cloudVisible = timeline >= 0.28 && timeline <= 0.72;

        return Stack(
          alignment: Alignment.center,
          children: [
            // This non-positioned child owns the row's finite height. The
            // surrounding workout list gives rows a loose vertical constraint,
            // so the visual layers below must never make the Stack expand.
            Opacity(
              // This is deliberately a binary visibility switch, not a fade:
              // the static field appears only once its moving pixel twin has
              // already formed the exact same number.
              // Keep this exact subtree mounted after a generated value is
              // edited. Replacing the Stack with a bare TextFormField here
              // disposes its EditableText and ejects the user from the
              // keyboard on the first deleted character.
              opacity: _isGenerated && incomingProgress < 1 ? 0 : 1,
              child: field,
            ),
            if (_isGenerated)
              if (_outgoingPixels case final outgoingPixels?
                  when timeline <= 0.30)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      key: const ValueKey('generated-value-morph-outgoing'),
                      painter: _PixelCirclePainter(
                        field: outgoingPixels,
                        progress: outgoingProgress,
                        towardCircle: true,
                        fromColor: widget.accentColor,
                        toColor: widget.accentColor,
                      ),
                    ),
                  ),
                ),
            if (_isGenerated && cloudVisible)
              Positioned.fill(
                child: IgnorePointer(
                  child: Center(
                    child: AiNeuralCloudOrbWidget(
                      size: _cloudSize,
                      showAmbientGlow: true,
                      // The live-workout animation stays monochrome: white
                      // on dark surfaces and black on light ones. It does not
                      // inherit the app's green primary accent.
                      baseColor: widget.accentColor,
                      accentColor: widget.accentColor,
                      // Bypasses the cloud's own easing so its circle meets
                      // the circle made by the number pixels on this frame.
                      morph: 0,
                      instantaneousMorph: cloudMorph,
                      tint: 0.4,
                      energy: 0.35,
                      flowSpeed: 2.2,
                    ),
                  ),
                ),
              ),
            if (_isGenerated)
              if (_incomingPixels case final incomingPixels?
                  when timeline >= 0.70 && timeline < 1)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      key: const ValueKey('generated-value-morph-incoming'),
                      painter: _PixelCirclePainter(
                        field: incomingPixels,
                        progress: incomingProgress,
                        towardCircle: false,
                        fromColor: widget.accentColor,
                        toColor: widget.restingColor,
                      ),
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}

class _PixelField {
  static const _goldenAngle = 2.399963229728653;

  final ui.Image glyph;
  final Float32List sources;
  final Float32List transforms;
  final Float32List positions;

  const _PixelField(this.glyph, this.sources, this.transforms, this.positions);

  static _PixelField? fromText(
    String text,
    TextStyle style,
    int scale,
    TextScaler textScaler,
  ) {
    if (text.isEmpty) return null;
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: style.copyWith(color: Colors.white),
      ),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout();
    final width = painter.width.ceil() + 2;
    final height = painter.height.ceil() + 2;
    // A long pasted value can exceed the field by orders of magnitude.
    // Leave it to the real, scrollable input instead of allocating an atlas.
    if (width > 512 || height > 128) {
      painter.dispose();
      return null;
    }
    // Rasterise the glyph once at display resolution. Each logical pixel
    // becomes a sprite, so the entire field needs one draw call per frame.
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(scale.toDouble());
    painter.paint(canvas, const Offset(1, 1));
    painter.dispose();
    final picture = recorder.endRecording();
    final glyph = picture.toImageSync(width * scale, height * scale);
    picture.dispose();

    final count = width * height;
    final sources = Float32List(4 * count);
    final transforms = Float32List(4 * count);
    final positions = Float32List(4 * count);
    for (var index = 0; index < count; index++) {
      final i = index * 4;
      final x = index % width;
      final y = index ~/ width;
      sources[i] = (x * scale).toDouble();
      sources[i + 1] = (y * scale).toDouble();
      sources[i + 2] = ((x + 1) * scale).toDouble();
      sources[i + 3] = ((y + 1) * scale).toDouble();
      transforms[i] = 1 / scale;
      final radius = math.sqrt((index + 0.5) / count) * _cloudRestingRadius;
      final angle = index * _goldenAngle;
      // Top left of each 1x1 cell in the text and in the spiral.
      positions[i] = x - width / 2 + _inputGlyphAlignmentOffset.dx;
      positions[i + 1] = y - height / 2 + _inputGlyphAlignmentOffset.dy;
      positions[i + 2] = math.cos(angle) * radius - 0.5;
      positions[i + 3] = math.sin(angle) * radius - 0.5;
    }
    return _PixelField(glyph, sources, transforms, positions);
  }

  void dispose() => glyph.dispose();
}

class _PixelCirclePainter extends CustomPainter {
  final _PixelField field;
  final double progress;
  final bool towardCircle;
  final Color fromColor;
  final Color toColor;

  const _PixelCirclePainter({
    required this.field,
    required this.progress,
    required this.towardCircle,
    required this.fromColor,
    required this.toColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final t = towardCircle ? progress : 1 - progress;
    final positions = field.positions;
    final transforms = field.transforms;
    for (var i = 0; i < transforms.length; i += 4) {
      transforms[i + 2] =
          size.width / 2 + positions[i] * (1 - t) + positions[i + 2] * t;
      transforms[i + 3] =
          size.height / 2 + positions[i + 1] * (1 - t) + positions[i + 3] * t;
    }
    canvas.drawRawAtlas(
      field.glyph,
      transforms,
      field.sources,
      null,
      null,
      null,
      Paint()
        ..filterQuality = FilterQuality.none
        ..isAntiAlias = false
        ..colorFilter = ColorFilter.mode(
          Color.lerp(fromColor, toColor, progress)!,
          BlendMode.srcIn,
        ),
    );
  }

  @override
  bool shouldRepaint(_PixelCirclePainter oldDelegate) =>
      oldDelegate.field != field ||
      oldDelegate.progress != progress ||
      oldDelegate.towardCircle != towardCircle ||
      oldDelegate.fromColor != fromColor ||
      oldDelegate.toColor != toColor;
}
