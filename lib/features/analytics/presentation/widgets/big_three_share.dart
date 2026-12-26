part of '../big_three_screen.dart';

class _RecordLine extends StatelessWidget {
  const _RecordLine(this.data);
  final BigThreeData data;
  @override
  Widget build(BuildContext context) {
    final points = data.scored;
    final best = points.map((p) => p.score!).reduce(math.max);
    final delta = points.last.score! - points.first.score!;
    final l = AppLocalizations.of(context)!;
    return Wrap(
      spacing: 14,
      runSpacing: 4,
      children: [
        Text(
          '${l.bigThreeBest}  ${_score(context, best)}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        if (points.length > 1)
          Text(
            '${delta > 0 ? "+" : ""}${_score(context, delta)} · ${l.statisticsOverviewSince(_date(context, points.first.date))}',
          ),
      ],
    );
  }
}

class _SharePreview extends StatefulWidget {
  final BigThreeData data;
  const _SharePreview(this.data);
  @override
  State<_SharePreview> createState() => _SharePreviewState();
}

class _SharePreviewState extends State<_SharePreview> {
  final image = GlobalKey();
  bool includeWeight = false;
  bool sharing = false;

  Future<void> share() async {
    setState(() => sharing = true);
    try {
      await WidgetsBinding.instance.endOfFrame;
      if (mounted) await const ShareService().shareWidgetAsImage(image);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.shareFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.contain,
                child: RepaintBoundary(
                  key: image,
                  child: BigThreeStory(
                    data: widget.data,
                    includeWeight: includeWeight,
                  ),
                ),
              ),
            ),
            SwitchListTile.adaptive(
              title: Text(l.measurementWeight),
              value: includeWeight,
              onChanged: sharing
                  ? null
                  : (v) => setState(() => includeWeight = v),
            ),
            FilledButton.icon(
              onPressed: sharing ? null : share,
              icon: const Icon(Icons.ios_share_rounded),
              label: Text(l.shareAsImage),
            ),
          ],
        ),
      ),
    );
  }
}

/// 360 × 640 logical pixels, exported at 3× by ShareService.
class BigThreeStory extends StatelessWidget {
  const BigThreeStory({
    super.key,
    required this.data,
    required this.includeWeight,
  });
  final BigThreeData data;
  final bool includeWeight;

  @override
  Widget build(BuildContext context) {
    context.watch<UnitService>();
    final l = AppLocalizations.of(context)!;
    final point = data.latest;
    const lime = Color(0xffdaff00);
    const muted = Color(0xffb7b9b1);
    const bold = TextStyle(fontWeight: FontWeight.w800, fontSize: 19);
    return MediaQuery.withNoTextScaling(
      child: Material(
        color: const Color(0xff10110f),
        child: DefaultTextStyle(
          style: const TextStyle(
            fontFamily: 'Inter',
            color: Colors.white,
            fontSize: 13,
          ),
          child: Container(
            width: 360,
            height: 640,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(1, -1),
                radius: 1,
                colors: [Color(0xff303824), Color(0xff10110f)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'BIG THREE',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      _date(context, point.date),
                      style: const TextStyle(color: muted),
                    ),
                  ],
                ),
                const Spacer(),
                Text(data.label, style: bold),
                FittedBox(
                  child: Text(
                    _score(context, point.score),
                    style: const TextStyle(
                      color: lime,
                      fontSize: 82,
                      height: 1.04,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -4,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _RecordLine(data),
                const Spacer(),
                for (int i = 0; i < 3; i++) ...[
                  const Divider(color: Colors.white24, height: 18),
                  Row(
                    children: [
                      CustomPaint(
                        size: const Size.square(28),
                        painter: _LiftSymbol(i, lime),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          data.name(context, i),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        data.weight(context, point.lifts[i]?.kg),
                        style: bold,
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .08),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(child: Text(l.shareTotal, style: bold)),
                      Text(
                        data.weight(context, point.total),
                        style: bold.copyWith(color: lime),
                      ),
                    ],
                  ),
                ),
                if (includeWeight)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      '${l.measurementWeight}   ${data.weight(context, point.weight!.kg)}',
                    ),
                  ),
                const Spacer(),
                Row(
                  children: [
                    SvgPicture.asset(
                      'assets/icon/train-libre_icon_dark_green_no_bg.svg',
                      width: 30,
                      height: 30,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: FittedBox(
                        alignment: Alignment.centerLeft,
                        fit: BoxFit.scaleDown,
                        child: Text('Train Libre', style: bold),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: FittedBox(
                        alignment: Alignment.centerRight,
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'trainlibre.com',
                          style: TextStyle(color: muted),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Side views of the squat, bench and hinge slots on a 28-point grid.
class _LiftSymbol extends CustomPainter {
  const _LiftSymbol(this.index, this.color);
  final int index;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final head = const [Offset(14, 4), Offset(5, 14), Offset(20, 6)][index];
    final plate = const [Offset(12, 10), Offset(10, 6), Offset(17, 21)][index];
    canvas.drawCircle(head, 2.4, paint);
    paint.style = PaintingStyle.stroke;
    final pose = switch (index) {
      0 =>
        Path()
          ..moveTo(12, 10)
          ..lineTo(7, 18)
          ..lineTo(19, 16)
          ..lineTo(16, 25)
          ..lineTo(21, 25)
          ..moveTo(12, 10)
          ..lineTo(18, 11),
      1 =>
        Path()
          ..moveTo(3, 19)
          ..lineTo(17, 19)
          ..moveTo(6, 19)
          ..lineTo(6, 25)
          ..moveTo(9, 16)
          ..lineTo(16, 16)
          ..lineTo(21, 13)
          ..lineTo(23, 24)
          ..lineTo(26, 24)
          ..moveTo(10, 16)
          ..lineTo(10, 6),
      _ =>
        Path()
          ..moveTo(17, 10)
          ..lineTo(6, 16)
          ..lineTo(12, 19)
          ..lineTo(10, 25)
          ..lineTo(14, 25)
          ..moveTo(17, 10)
          ..lineTo(17, 21),
    };
    canvas.drawPath(pose, paint);
    canvas.drawCircle(plate, 3.8, paint..strokeWidth = 1.6);
  }

  @override
  bool shouldRepaint(_LiftSymbol old) =>
      index != old.index || color != old.color;
}
