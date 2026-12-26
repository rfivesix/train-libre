part of 'community_survey_screen.dart';

const _uses = [
  'workouts',
  'nutrition',
  'weight_loss',
  'muscle_gain',
  'strength',
  'statistics',
  'sleep',
  'health',
  'supplements',
  'ai',
  'plans',
  'habits',
  'other',
];
const _useIcons = [
  LucideIcons.dumbbell,
  LucideIcons.utensils,
  LucideIcons.scale,
  LucideIcons.biceps_flexed,
  LucideIcons.trophy,
  LucideIcons.chart_no_axes_combined,
  LucideIcons.moon,
  LucideIcons.heart_pulse,
  LucideIcons.pill,
  LucideIcons.sparkles,
  LucideIcons.calendar_days,
  LucideIcons.repeat,
  LucideIcons.ellipsis,
];
const _features = [
  'watch',
  'animations',
  'social',
  'plans',
  'statistics',
  'benchmarks',
  'layout',
  'tablet',
  'meals',
  'managed_ai',
  'sync',
  'streaks',
  'shortcuts',
  'improve',
];
const _featureIcons = [
  LucideIcons.watch,
  LucideIcons.play,
  LucideIcons.users,
  LucideIcons.notebook_tabs,
  LucideIcons.chart_no_axes_combined,
  LucideIcons.trophy,
  LucideIcons.sliders_horizontal,
  LucideIcons.tablet,
  LucideIcons.utensils,
  LucideIcons.sparkles,
  LucideIcons.cloud,
  LucideIcons.flame,
  LucideIcons.zap,
  LucideIcons.wrench,
];

extension _Questions on _SurveyState {
  Widget heading(String text, [String? hint]) => Padding(
    padding: const EdgeInsets.only(bottom: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.12,
            letterSpacing: -.65,
          ),
        ),
        if (hint != null) ...[
          const SizedBox(height: 10),
          Text(
            hint,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ],
    ),
  );
  Widget sub(String text) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 10),
    child: Text(
      text,
      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
    ),
  );

  Widget tile(
    SurveyField field,
    String option,
    String label, {
    IconData? icon,
    String? detail,
    bool compact = false,
  }) {
    final selected = answers.has(field, option);
    final rank = field == SurveyField.priorities;
    final index = rank ? answers.values(field).indexOf(option) : -1;
    final text = Text(
      label,
      style: theme.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        height: 1.25,
      ),
    );
    final symbol = icon == null
        ? null
        : Icon(
            icon,
            size: compact ? 21 : 23,
            color: selected ? cs.primary : cs.onSurfaceVariant,
          );
    final indicator = rank && selected
        ? Semantics(
            button: index > 0,
            label: '${index + 1}',
            child: InkWell(
              onTap: index == 0
                  ? null
                  : () => update(() => answers.moveUp(index)),
              child: SizedBox(
                width: 44,
                height: 44,
                child: Center(
                  child: CircleAvatar(
                    radius: 19,
                    backgroundColor: cs.primary,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${index + 1}',
                            style: TextStyle(
                              color: cs.onPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (index > 0)
                            Icon(
                              LucideIcons.chevron_up,
                              size: 12,
                              color: cs.onPrimary,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          )
        : Icon(
            selected ? LucideIcons.circle_dot : LucideIcons.circle,
            size: 18,
            color: selected ? cs.primary : cs.outline,
          );
    final radius = BorderRadius.circular(DesignConstants.borderRadiusL);
    return Semantics(
      selected: selected,
      button: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          borderRadius: radius,
          color: selected ? cs.primary.withValues(alpha: .09) : theme.cardColor,
          border: Border.all(
            width: 1.3,
            color: selected
                ? cs.primary
                : cs.outlineVariant.withValues(alpha: .42),
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: ValueKey('${field.name}-$option'),
            borderRadius: radius,
            onTap: () => choose(field, option),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                14,
                rank ? 6 : 14,
                rank ? 6 : 14,
                rank ? 6 : 14,
              ),
              child: compact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [?symbol, indicator],
                        ),
                        const SizedBox(height: 12),
                        text,
                      ],
                    )
                  : Row(
                      children: [
                        if (symbol != null) ...[
                          symbol,
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              text,
                              if (detail != null) ...[
                                const SizedBox(height: 5),
                                Text(
                                  detail,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (rank)
                          SizedBox.square(
                            dimension: 44,
                            child: Center(child: indicator),
                          )
                        else
                          indicator,
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget choices(
    SurveyField field,
    List<String> keys,
    String labels, {
    List<IconData>? icons,
    String? details,
    bool grid = false,
    bool chips = false,
  }) {
    final names = labels.split(' · ');
    final descriptions = details?.split(' · ');
    assert(keys.length == names.length);
    if (chips) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (i, k) in keys.indexed)
            ChoiceChip(
              label: Text(names[i]),
              selected: answers.has(field, k),
              showCheckmark: false,
              selectedColor: cs.primary,
              labelStyle: TextStyle(
                color: answers.has(field, k) ? cs.onPrimary : cs.onSurface,
              ),
              onSelected: (_) => update(() => answers.toggle(field, k)),
            ),
        ],
      );
    }
    final compact =
        grid &&
        MediaQuery.textScalerOf(context).scale(14) < 19 &&
        MediaQuery.sizeOf(context).width >= 350;
    final widgets = [
      for (final (i, k) in keys.indexed)
        tile(
          field,
          k,
          names[i],
          icon: icons?[i],
          detail: descriptions?[i],
          compact: compact,
        ),
    ];
    if (compact) return AppCardGrid(children: widgets);
    return Column(
      children: [
        for (final w in widgets)
          Padding(padding: const EdgeInsets.only(bottom: 9), child: w),
      ],
    );
  }

  Widget field(
    TextEditingController controller,
    String hint,
    int maxLength,
    ValueChanged<String> changed,
  ) => TextField(
    controller: controller,
    maxLength: maxLength,
    onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
    minLines: maxLength > 200 ? 3 : 1,
    maxLines: maxLength > 200 ? 6 : 2,
    textCapitalization: TextCapitalization.sentences,
    onChanged: (v) => setStateFromField(changed, v),
    decoration: InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: theme.cardColor,
      contentPadding: const EdgeInsets.all(14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
    ),
  );

  Widget communityScale() {
    const fields = [
      SurveyField.friends,
      SurveyField.sharing,
      SurveyField.discovering,
      SurveyField.people,
    ];
    final titles = l.surveySocialItems.split(' · ');
    final labels = l.surveyImportance.split(' · ');
    return SummaryCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (final label in labels)
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
          for (final (i, field) in fields.indexed) ...[
            if (i > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 14, 6, 0),
              child: Text(
                titles[i],
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            importanceTrack(field, titles[i], labels),
          ],
        ],
      ),
    );
  }

  Widget importanceTrack(SurveyField field, String title, List<String> labels) {
    const levels = ['none', 'low', 'important', 'very'];
    final selected = levels.indexWhere((v) => answers.has(field, v));
    return LayoutBuilder(
      builder: (context, constraints) {
        final cell = constraints.maxWidth / levels.length;
        void drag(double x) {
          final level = levels[(x / cell).floor().clamp(0, levels.length - 1)];
          if (!answers.has(field, level)) choose(field, level);
        }

        return GestureDetector(
          onHorizontalDragStart: (d) => drag(d.localPosition.dx),
          onHorizontalDragUpdate: (d) => drag(d.localPosition.dx),
          child: SizedBox(
            height: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: cell / 2),
                  child: LinearProgressIndicator(
                    value: selected < 0 ? 0 : selected / (levels.length - 1),
                    minHeight: 3,
                    color: cs.primary,
                    backgroundColor: cs.onSurface.withValues(alpha: .17),
                    stopIndicatorRadius: 0,
                    trackGap: 0,
                  ),
                ),
                Row(
                  children: [
                    for (final (i, level) in levels.indexed)
                      Expanded(
                        child: Semantics(
                          label: '$title, ${labels[i]}',
                          button: true,
                          selected: i == selected,
                          child: GestureDetector(
                            key: ValueKey('${field.name}-$level'),
                            behavior: HitTestBehavior.opaque,
                            onTap: () => choose(field, level),
                            child: Center(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                width: i == selected ? 20 : 10,
                                height: i == selected ? 20 : 10,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: i <= selected
                                      ? cs.primary
                                      : Color.alphaBlend(
                                          cs.onSurface.withValues(alpha: .3),
                                          theme.cardColor,
                                        ),
                                  border: i == selected
                                      ? Border.all(color: cs.primary, width: 5)
                                      : null,
                                ),
                                child: i == selected
                                    ? DecoratedBox(
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: cs.onPrimary,
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> questions(int page) {
    switch (page) {
      case 0:
        final uses = answers.values(SurveyField.uses);
        return [
          heading(l.surveyUses, '${l.surveyMultiple} ${l.surveyOptional}'),
          choices(
            SurveyField.uses,
            _uses,
            l.surveyUseOptions,
            icons: _useIcons,
            grid: true,
          ),
          if (uses.contains('other')) ...[
            const SizedBox(height: 12),
            field(
              other,
              l.surveyUseOptions.split(' · ').last,
              120,
              (v) => answers.other = v,
            ),
            Text(l.surveyPrivate, style: theme.textTheme.bodySmall),
          ],
          if (uses.length > 1) ...[
            sub(l.surveyPrimary),
            choices(
              SurveyField.primary,
              uses,
              uses
                  .map((k) => l.surveyUseOptions.split(' · ')[_uses.indexOf(k)])
                  .join(' · '),
              chips: true,
            ),
          ],
        ];
      case 1:
        return [
          heading(l.surveyLayout, l.surveyLayoutHint),
          choices(
            SurveyField.layout,
            ['training', 'nutrition', 'all', 'custom'],
            l.surveyLayoutOptions,
            details: l.surveyLayoutDetail,
            icons: [
              LucideIcons.dumbbell,
              LucideIcons.utensils,
              LucideIcons.layout_grid,
              LucideIcons.sliders_horizontal,
            ],
          ),
        ];
      case 2:
        final labels = l.surveyFeatures.split(' · ');
        return [
          heading(l.surveyPriorities, l.surveyRankHint),
          for (final i in order)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: tile(
                SurveyField.priorities,
                _features[i],
                labels[i],
                icon: _featureIcons[i],
              ),
            ),
        ];
      case 3:
        return [
          heading(l.surveyWatch),
          choices(
            SurveyField.watch,
            ['apple', 'wear_os', 'garmin', 'other', 'later', 'never'],
            l.surveyWatchOptions,
            icons: [
              LucideIcons.watch,
              LucideIcons.watch,
              LucideIcons.watch,
              LucideIcons.watch,
              LucideIcons.clock_3,
              LucideIcons.x,
            ],
          ),
          if (answers.wantsWatch) ...[
            sub(l.surveyWatchActions),
            choices(SurveyField.watchActions, [
              'sets',
              'weights',
              'rest',
              'pulse',
              'standalone',
              'food',
            ], l.surveyWatchTasks),
          ],
        ];
      case 4:
        return [
          heading(l.surveySocial),
          communityScale(),
          sub(l.surveyPublish),
          choices(SurveyField.publishing, [
            'public',
            'friends',
            'maybe',
            'browse',
            'no',
          ], l.surveyPublishing),
        ];
      case 5:
        return [
          heading(l.surveyAi, l.surveyAiHint),
          choices(
            SurveyField.ai,
            ['own', 'paid', 'free', 'local', 'none', 'setup'],
            l.surveyAiOptions,
            icons: [
              LucideIcons.key_round,
              LucideIcons.sparkles,
              LucideIcons.gift,
              LucideIcons.smartphone,
              LucideIcons.x,
              LucideIcons.info,
            ],
          ),
          if (answers.wantsPaidAi) ...[
            sub(l.surveyPrice),
            choices(
              SurveyField.price,
              ['up_to_2', '3_5', '6_8', '9_plus'],
              l.surveyPrices,
              chips: true,
            ),
          ],
        ];
      case 6:
        return [
          heading(l.surveyStyle),
          sub(l.surveyStats),
          choices(
            SurveyField.statistics,
            ['less', 'right', 'more'],
            l.surveyStatsOptions,
            chips: true,
          ),
          sub(l.surveyDesign),
          choices(SurveyField.design, [
            'minimal',
            'personal',
            'playful',
            'custom',
          ], l.surveyDesignOptions),
          sub(l.surveyMotivation),
          choices(
            SurveyField.motivation,
            ['streaks', 'badges', 'weekly', 'year', 'themes', 'none'],
            l.surveyRewards,
            chips: true,
          ),
        ];
      default:
        final rating = answers.values(SurveyField.rating).firstOrNull;
        return [
          heading(l.surveyRating),
          SummaryCard(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(
                    end: rating == null ? 0.5 : (int.parse(rating) - 1) / 9,
                  ),
                  duration: Duration(
                    milliseconds: MediaQuery.disableAnimationsOf(context)
                        ? 0
                        : 280,
                  ),
                  curve: Curves.easeOutCubic,
                  builder: (_, value, child) => CustomPaint(
                    size: const Size.square(72),
                    painter: _RatingFace(value, answered: rating != null),
                  ),
                ),
                const SizedBox(height: 14),
                for (int start in [1, 6])
                  Row(
                    children: [
                      for (int i = start; i < start + 5; i++)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(3),
                            child: Semantics(
                              selected: rating == '$i',
                              child: Material(
                                color: rating == '$i'
                                    ? _RatingFace.color((i - 1) / 9)
                                    : cs.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(14),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () => update(
                                    () => answers.toggle(
                                      SurveyField.rating,
                                      '$i',
                                    ),
                                  ),
                                  child: Container(
                                    alignment: Alignment.center,
                                    constraints: const BoxConstraints(
                                      minHeight: 44,
                                    ),
                                    child: Text(
                                      '$i',
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: rating == '$i'
                                                ? Colors.black
                                                : cs.onSurface,
                                          ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.surveyLow,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        l.surveyHigh,
                        textAlign: TextAlign.end,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          sub(l.surveyWrite),
          field(comment, l.surveyHint, 1500, (v) => answers.note = v),
          Text(
            l.surveyPrivate,
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
          if (answers.properties.isEmpty)
            Text(l.surveyEmpty, style: theme.textTheme.bodySmall),
        ];
    }
  }
}

class _RatingFace extends CustomPainter {
  const _RatingFace(this.value, {required this.answered});
  final double value;
  final bool answered;

  static Color color(double t) {
    const middle = Color(0xFFFFA238);
    return t < .5
        ? Color.lerp(const Color(0xFFFF545E), middle, t * 2)!
        : Color.lerp(middle, const Color(0xFF52DF82), (t - .5) * 2)!;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final tint = answered ? color(value) : const Color(0xFFD8DBE2);
    final center = size.center(Offset.zero);
    canvas.drawCircle(
      center,
      s * .43,
      Paint()
        ..color = tint.withValues(alpha: .28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawCircle(
      center,
      s * .48,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(Colors.white, tint, .62)!, tint],
        ).createShader(Offset.zero & size),
    );
    final ink = Paint()
      ..color = const Color(0xFF18191B)
      ..strokeCap = StrokeCap.round;
    for (final x in [.34, .66]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x * s, .395 * s),
          width: .092 * s,
          height: .126 * s,
        ),
        ink,
      );
    }
    final bend = value * 2 - 1;
    final y = s * (.655 - .072 * bend);
    final half = s * (.167 + .045 * bend);
    final path = Path()
      ..moveTo(center.dx - half, y)
      ..quadraticBezierTo(center.dx, y + s * .29 * bend, center.dx + half, y);
    canvas.drawPath(
      path,
      ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * .054,
    );
  }

  @override
  bool shouldRepaint(_RatingFace old) =>
      value != old.value || answered != old.answered;
}
