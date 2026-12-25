import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../generated/app_localizations.dart';
import '../../../../services/haptic_feedback_service.dart';
import '../../../../services/unit_service.dart';
import '../../../../util/design_constants.dart';
import '../../../../widgets/common/app_button.dart';
import '../../../../widgets/common/app_segmented_control.dart';
import '../../../../widgets/common/platform_adaptive_switch_list_tile.dart';
import '../../../../widgets/common/summary_card.dart';
import '../../../app/presentation/widgets/glass_bottom_menu.dart';
import '../../domain/any_chart/any_chart_models.dart';
import '../../domain/any_chart/any_chart_profile_repository.dart';
import 'any_chart_l10n.dart';

/// Special sentinel returned by [showAnyChartMetricPickerSheet] when the user
/// removes the secondary metric to view a single metric.
const String anyChartClearSecondarySentinel = '__any_chart_clear_secondary__';

/// Opens a searchable, categorized Glass Bottom Menu to pick any metric in
/// Train Libre.
Future<String?> showAnyChartMetricPickerSheet({
  required BuildContext context,
  required List<AnyChartMetricDescriptor> catalog,
  required String? selectedMetricId,
  required String? otherSelectedMetricId,
  required bool allowClear,
}) {
  final l10n = AppLocalizations.of(context)!;
  return showGlassBottomMenu<String>(
    context: context,
    title: l10n.anyChartSelectMetricTitle,
    expandToFullHeight: true,
    contentBuilder: (sheetContext, dismiss) {
      return _AnyChartMetricPickerContent(
        catalog: catalog,
        selectedMetricId: selectedMetricId,
        otherSelectedMetricId: otherSelectedMetricId,
        allowClear: allowClear,
        onPick: (id) => Navigator.of(sheetContext).pop(id),
      );
    },
  );
}

class _AnyChartMetricPickerContent extends StatefulWidget {
  const _AnyChartMetricPickerContent({
    required this.catalog,
    required this.selectedMetricId,
    required this.otherSelectedMetricId,
    required this.allowClear,
    required this.onPick,
  });

  final List<AnyChartMetricDescriptor> catalog;
  final String? selectedMetricId;
  final String? otherSelectedMetricId;
  final bool allowClear;
  final ValueChanged<String> onPick;

  @override
  State<_AnyChartMetricPickerContent> createState() =>
      _AnyChartMetricPickerContentState();
}

class _AnyChartMetricPickerContentState
    extends State<_AnyChartMetricPickerContent> {
  final TextEditingController _searchController = TextEditingController();
  AnyChartMetricCategory? _selectedCategory;
  bool _onlyWithData = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final units = Provider.of<UnitService>(context);
    final query = _searchController.text.trim().toLowerCase();

    final hasAnyRecorded = widget.catalog.any((m) => m.hasRecordedData);
    final availableCategories = <AnyChartMetricCategory>[
      for (final cat in AnyChartMetricCategory.values)
        if (widget.catalog.any((m) => m.category == cat)) cat,
    ];

    final filtered = widget.catalog.where((m) {
      if (_selectedCategory != null && m.category != _selectedCategory) {
        return false;
      }
      if (_onlyWithData && !m.hasRecordedData) {
        return false;
      }
      if (query.isEmpty) return true;
      final label = AnyChartL10n.metricLabel(l10n, m).toLowerCase();
      final cat = AnyChartL10n.categoryLabel(l10n, m.category).toLowerCase();
      final unit = m.unitSuffix(units).toLowerCase();
      return label.contains(query) ||
          cat.contains(query) ||
          unit.contains(query) ||
          m.id.toLowerCase().contains(query);
    }).toList(growable: false);

    // Group by category in canonical order, sorting metrics with recorded data
    // first within each category so active data is effortless to find.
    final grouped = <AnyChartMetricCategory, List<AnyChartMetricDescriptor>>{};
    for (final m in filtered) {
      grouped.putIfAbsent(m.category, () => []).add(m);
    }
    for (final list in grouped.values) {
      list.sort((a, b) {
        if (a.hasRecordedData != b.hasRecordedData) {
          return a.hasRecordedData ? -1 : 1;
        }
        return 0;
      });
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Search field
        Padding(
          padding: const EdgeInsets.only(bottom: DesignConstants.spacingS),
          child: TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.anyChartSearchMetricsHint,
              prefixIcon: const Icon(LucideIcons.search, size: 18),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(LucideIcons.x, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    ),
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(
                  DesignConstants.borderRadiusM,
                ),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: theme.brightness == Brightness.dark
                  ? DesignConstants.summaryCardSecondaryDarkMode
                  : DesignConstants.summaryCardSecondaryLightMode,
            ),
          ),
        ),

        // Category pills + optional "With data only" filter
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _categoryChip(
                context: context,
                label: l10n.anyChartCategoryAll,
                selected: _selectedCategory == null,
                onTap: () => setState(() => _selectedCategory = null),
              ),
              if (hasAnyRecorded) ...[
                const SizedBox(width: 6),
                _categoryChip(
                  context: context,
                  label: l10n.anyChartOnlyWithData,
                  selected: _onlyWithData,
                  accentOverride: const Color(0xFF10B981),
                  onTap: () => setState(() => _onlyWithData = !_onlyWithData),
                ),
              ],
              for (final cat in availableCategories) ...[
                const SizedBox(width: 6),
                _categoryChip(
                  context: context,
                  label: AnyChartL10n.categoryLabel(l10n, cat),
                  selected: _selectedCategory == cat,
                  onTap: () => setState(() => _selectedCategory = cat),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: DesignConstants.spacingM),

        Expanded(
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.only(bottom: DesignConstants.spacingL),
            children: [
              if (widget.allowClear && widget.selectedMetricId != null) ...[
                SummaryCard(
                  margin: EdgeInsets.zero,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  useSecondarySurface: true,
                  onTap: () {
                    HapticFeedbackService.instance.selectionFeedback();
                    widget.onPick(anyChartClearSecondarySentinel);
                  },
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.circle_minus,
                        size: 18,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.anyChartRemoveSecondMetric,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: DesignConstants.spacingM),
              ],
              if (grouped.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text(
                      l10n.anyChartNoMatchingMetrics,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else
                for (final cat in availableCategories)
                  if (grouped.containsKey(cat)) ...[
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 6, top: 6),
                      child: Text(
                        AnyChartL10n.categoryLabel(l10n, cat).toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          letterSpacing:
                              DesignConstants.sectionHeaderLetterSpacing,
                          fontWeight: DesignConstants.sectionHeaderFontWeight,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    SummaryCard(
                      margin: const EdgeInsets.only(
                        bottom: DesignConstants.spacingM,
                      ),
                      padding: EdgeInsets.zero,
                      useSecondarySurface: true,
                      child: Column(
                        children: [
                          for (var i = 0; i < grouped[cat]!.length; i++) ...[
                            if (i > 0)
                              Divider(
                                height: 1,
                                indent: 48,
                                color: theme.colorScheme.outline.withValues(
                                  alpha: 0.12,
                                ),
                              ),
                            _buildMetricRow(
                              context: context,
                              l10n: l10n,
                              units: units,
                              descriptor: grouped[cat]![i],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMetricRow({
    required BuildContext context,
    required AppLocalizations l10n,
    required UnitService units,
    required AnyChartMetricDescriptor descriptor,
  }) {
    final theme = Theme.of(context);
    final isSelected = descriptor.id == widget.selectedMetricId;
    final isOther = descriptor.id == widget.otherSelectedMetricId;
    final unit = descriptor.unitSuffix(units);

    return InkWell(
      key: Key('any_chart_metric_row_${descriptor.id}'),
      onTap: () {
        HapticFeedbackService.instance.selectionFeedback();
        widget.onPick(descriptor.id);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: descriptor.defaultAccentColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                descriptor.icon,
                size: 16,
                color: descriptor.defaultAccentColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AnyChartL10n.metricLabel(l10n, descriptor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  if (unit.isNotEmpty)
                    Text(
                      unit,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            if (descriptor.hasRecordedData)
              Container(
                width: 7,
                height: 7,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.85),
                  shape: BoxShape.circle,
                ),
              ),
            if (isSelected)
              Icon(
                LucideIcons.check,
                size: 18,
                color: theme.colorScheme.primary,
              )
            else if (isOther)
              Icon(
                LucideIcons.arrow_left_right,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
  }

  Widget _categoryChip({
    required BuildContext context,
    required String label,
    required bool selected,
    required VoidCallback onTap,
    Color? accentOverride,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeColor = accentOverride ?? theme.colorScheme.primary;
    final bg = selected
        ? activeColor.withValues(alpha: isDark ? 0.28 : 0.16)
        : (isDark
              ? DesignConstants.summaryCardSecondaryDarkMode
              : DesignConstants.summaryCardSecondaryLightMode);
    return GestureDetector(
      onTap: () {
        HapticFeedbackService.instance.selectionFeedback();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: selected
              ? Border.all(color: activeColor.withValues(alpha: 0.55))
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? activeColor : theme.colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the compact Chart Options glass sheet (chart type, per-series display,
/// smoothing, lag offset, and data points toggle) with live updates.
Future<void> showAnyChartOptionsSheet({
  required BuildContext context,
  required AnyChartProfile profile,
  required String primaryLabel,
  required String? secondaryLabel,
  required ValueChanged<AnyChartProfile> onChanged,
}) {
  final l10n = AppLocalizations.of(context)!;
  return showGlassBottomMenu<void>(
    context: context,
    title: l10n.anyChartOptionsTitle,
    contentBuilder: (sheetContext, dismiss) {
      return _AnyChartOptionsSheetContent(
        initialProfile: profile,
        primaryLabel: primaryLabel,
        secondaryLabel: secondaryLabel,
        onChanged: onChanged,
        onDone: dismiss,
      );
    },
  );
}

class _AnyChartOptionsSheetContent extends StatefulWidget {
  const _AnyChartOptionsSheetContent({
    required this.initialProfile,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.onChanged,
    required this.onDone,
  });

  final AnyChartProfile initialProfile;
  final String primaryLabel;
  final String? secondaryLabel;
  final ValueChanged<AnyChartProfile> onChanged;
  final VoidCallback onDone;

  @override
  State<_AnyChartOptionsSheetContent> createState() =>
      _AnyChartOptionsSheetContentState();
}

class _AnyChartOptionsSheetContentState
    extends State<_AnyChartOptionsSheetContent> {
  late AnyChartProfile _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.initialProfile;
  }

  void _update(AnyChartProfile next) {
    setState(() => _draft = next);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final hasSecondary = widget.secondaryLabel != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Chart view mode
        _sectionLabel(theme, l10n.anyChartModeLabel),
        AppSegmentedControl<AnyChartViewMode>(
          groupValue: _draft.viewMode,
          children: {
            AnyChartViewMode.auto: l10n.anyChartModeAuto,
            AnyChartViewMode.line: l10n.anyChartModeLine,
            AnyChartViewMode.bar: l10n.anyChartModeBar,
            AnyChartViewMode.scatter: l10n.anyChartModeScatter,
          },
          onValueChanged: (mode) => _update(
            _draft.copyWith(
              viewMode: mode,
              primaryStyle: AnyChartSeriesStyle.auto,
              secondaryStyle: AnyChartSeriesStyle.auto,
            ),
          ),
        ),

        // 2. Per-series style (when in time-series view)
        if (_draft.viewMode != AnyChartViewMode.scatter) ...[
          const SizedBox(height: DesignConstants.spacingL),
          _sectionLabel(theme, l10n.anyChartSeriesStyleLabel),
          SummaryCard(
            margin: EdgeInsets.zero,
            useSecondarySurface: true,
            padding: const EdgeInsets.all(DesignConstants.spacingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.primaryLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                AppSegmentedControl<AnyChartSeriesStyle>(
                  height: 32,
                  groupValue: _draft.primaryStyle,
                  children: {
                    AnyChartSeriesStyle.auto: l10n.anyChartModeAuto,
                    AnyChartSeriesStyle.line: l10n.anyChartModeLine,
                    AnyChartSeriesStyle.bar: l10n.anyChartModeBar,
                    AnyChartSeriesStyle.area: l10n.anyChartStyleArea,
                  },
                  onValueChanged: (style) =>
                      _update(_draft.copyWith(primaryStyle: style)),
                ),
                if (hasSecondary) ...[
                  const SizedBox(height: DesignConstants.spacingM),
                  Text(
                    widget.secondaryLabel!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  AppSegmentedControl<AnyChartSeriesStyle>(
                    height: 32,
                    groupValue: _draft.secondaryStyle,
                    children: {
                      AnyChartSeriesStyle.auto: l10n.anyChartModeAuto,
                      AnyChartSeriesStyle.line: l10n.anyChartModeLine,
                      AnyChartSeriesStyle.bar: l10n.anyChartModeBar,
                      AnyChartSeriesStyle.area: l10n.anyChartStyleArea,
                    },
                    onValueChanged: (style) =>
                        _update(_draft.copyWith(secondaryStyle: style)),
                  ),
                ],
              ],
            ),
          ),
        ],

        // 3. Shift / Lag offset for Metric 2
        if (hasSecondary) ...[
          const SizedBox(height: DesignConstants.spacingL),
          _sectionLabel(theme, l10n.anyChartLagTitle),
          AppSegmentedControl<int>(
            groupValue: _draft.secondaryLagDays,
            children: const {
              -1: '-1',
              0: '0',
              1: '+1',
              2: '+2',
            },
            onValueChanged: (lag) =>
                _update(_draft.copyWith(secondaryLagDays: lag)),
          ),
          if (_draft.secondaryLagDays != 0) ...[
            const SizedBox(height: 6),
            Text(
              l10n.anyChartLagSubtitle(
                AnyChartL10n.formatLagOffset(_draft.secondaryLagDays),
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],

        // 4. Toggles (Smoothing & Data points)
        const SizedBox(height: DesignConstants.spacingL),
        SummaryCard(
          margin: EdgeInsets.zero,
          padding: EdgeInsets.zero,
          useSecondarySurface: true,
          child: Column(
            children: [
              PlatformAdaptiveSwitchListTile(
                value: _draft.smoothingEnabled,
                title: Text(l10n.anyChartSmoothingTitle),
                subtitle: Text(
                  l10n.anyChartSmoothingSubtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                onChanged: (val) =>
                    _update(_draft.copyWith(smoothingEnabled: val)),
              ),
              if (_draft.viewMode != AnyChartViewMode.scatter) ...[
                Divider(
                  height: 1,
                  indent: 16,
                  color: theme.colorScheme.outline.withValues(alpha: 0.12),
                ),
                PlatformAdaptiveSwitchListTile(
                  value: _draft.showDataPoints,
                  title: Text(l10n.anyChartShowPointsTitle),
                  onChanged: (val) =>
                      _update(_draft.copyWith(showDataPoints: val)),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: DesignConstants.spacingL),
        AppButton.primary(
          label: l10n.doneButtonLabel,
          onPressed: widget.onDone,
        ),
      ],
    );
  }

  Widget _sectionLabel(ThemeData theme, String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        label.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          letterSpacing: DesignConstants.sectionHeaderLetterSpacing,
          fontWeight: DesignConstants.sectionHeaderFontWeight,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Result actions emitted by [showAnyChartProfileSheet].
sealed class AnyChartProfileAction {
  const AnyChartProfileAction();
}

class AnyChartSelectProfileAction extends AnyChartProfileAction {
  const AnyChartSelectProfileAction(this.profileId);
  final String profileId;
}

class AnyChartCreateProfileAction extends AnyChartProfileAction {
  const AnyChartCreateProfileAction(this.name);
  final String name;
}

class AnyChartRenameProfileAction extends AnyChartProfileAction {
  const AnyChartRenameProfileAction(this.profileId, this.newName);
  final String profileId;
  final String newName;
}

class AnyChartDeleteProfileAction extends AnyChartProfileAction {
  const AnyChartDeleteProfileAction(this.profileId);
  final String profileId;
}

class AnyChartResetProfilesAction extends AnyChartProfileAction {
  const AnyChartResetProfilesAction();
}

/// Opens the Profile Switcher & Manager glass bottom sheet.
Future<AnyChartProfileAction?> showAnyChartProfileSheet({
  required BuildContext context,
  required AnyChartProfileState state,
  required String Function(String metricId) resolveMetricLabel,
}) {
  final l10n = AppLocalizations.of(context)!;
  return showGlassBottomMenu<AnyChartProfileAction>(
    context: context,
    title: l10n.anyChartProfilesTitle,
    contentBuilder: (sheetContext, dismiss) {
      return _AnyChartProfileSheetContent(
        state: state,
        resolveMetricLabel: resolveMetricLabel,
        onAction: (action) => Navigator.of(sheetContext).pop(action),
      );
    },
  );
}

class _AnyChartProfileSheetContent extends StatelessWidget {
  const _AnyChartProfileSheetContent({
    required this.state,
    required this.resolveMetricLabel,
    required this.onAction,
  });

  final AnyChartProfileState state;
  final String Function(String metricId) resolveMetricLabel;
  final ValueChanged<AnyChartProfileAction> onAction;

  Future<void> _promptName(
    BuildContext context, {
    required String title,
    required String initialText,
    required String hintText,
    required String confirmLabel,
    required ValueChanged<String> onConfirm,
  }) async {
    final controller = TextEditingController(text: initialText);
    final result = await showGlassBottomMenu<String>(
      context: context,
      title: title,
      contentBuilder: (dialogCtx, _) {
        final theme = Theme.of(dialogCtx);
        void submit() {
          final text = controller.text.trim();
          Navigator.of(dialogCtx).pop(text.isEmpty ? hintText : text);
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => submit(),
              decoration: InputDecoration(
                hintText: hintText,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    DesignConstants.borderRadiusM,
                  ),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: theme.brightness == Brightness.dark
                    ? DesignConstants.summaryCardSecondaryDarkMode
                    : DesignConstants.summaryCardSecondaryLightMode,
              ),
            ),
            const SizedBox(height: DesignConstants.spacingL),
            AppButton.primary(label: confirmLabel, onPressed: submit),
          ],
        );
      },
    );
    controller.dispose();
    if (result != null && result.trim().isNotEmpty) {
      onConfirm(result.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final nextNum = AnyChartProfileRepository.nextAutoProfileNumber(
      existingProfiles: state.profiles,
      resolveDisplayName: (p) => AnyChartL10n.profileName(l10n, p),
      formatAutoName: (n) => l10n.anyChartProfileDefaultName(n),
    );
    final nextAutoName = l10n.anyChartProfileDefaultName(nextNum);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SummaryCard(
          margin: EdgeInsets.zero,
          padding: EdgeInsets.zero,
          useSecondarySurface: true,
          child: Column(
            children: [
              for (var i = 0; i < state.profiles.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    indent: 16,
                    color: theme.colorScheme.outline.withValues(alpha: 0.12),
                  ),
                _buildProfileRow(context, l10n, state.profiles[i]),
              ],
            ],
          ),
        ),
        const SizedBox(height: DesignConstants.spacingL),
        AppButton.primary(
          icon: LucideIcons.plus,
          label: l10n.anyChartNewProfile,
          onPressed: () {
            _promptName(
              context,
              title: l10n.anyChartNewProfile,
              initialText: '',
              hintText: nextAutoName,
              confirmLabel: l10n.save,
              onConfirm: (name) => onAction(AnyChartCreateProfileAction(name)),
            );
          },
        ),
        const SizedBox(height: DesignConstants.spacingS),
        Center(
          child: TextButton(
            onPressed: () {
              HapticFeedbackService.instance.selectionFeedback();
              onAction(const AnyChartResetProfilesAction());
            },
            child: Text(
              l10n.anyChartResetProfiles,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileRow(
    BuildContext context,
    AppLocalizations l10n,
    AnyChartProfile profile,
  ) {
    final theme = Theme.of(context);
    final isActive = profile.id == state.activeProfileId;
    final displayName = AnyChartL10n.profileName(l10n, profile);
    final primaryName = resolveMetricLabel(profile.primaryMetricId);
    final subtitle = profile.secondaryMetricId == null
        ? primaryName
        : '$primaryName · ${resolveMetricLabel(profile.secondaryMetricId!)}';

    return InkWell(
      key: Key('any_chart_profile_row_${profile.id}'),
      onTap: () {
        HapticFeedbackService.instance.selectionFeedback();
        onAction(AnyChartSelectProfileAction(profile.id));
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
        child: Row(
          children: [
            Icon(
              isActive ? LucideIcons.circle_check : LucideIcons.circle,
              size: 18,
              color: isActive
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              key: Key('any_chart_rename_profile_${profile.id}'),
              tooltip: l10n.anyChartRenameProfile,
              icon: Icon(
                LucideIcons.pencil,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              onPressed: () {
                _promptName(
                  context,
                  title: l10n.anyChartRenameProfile,
                  initialText: displayName,
                  hintText: l10n.anyChartProfileNameHint,
                  confirmLabel: l10n.save,
                  onConfirm: (newName) =>
                      onAction(AnyChartRenameProfileAction(profile.id, newName)),
                );
              },
            ),
            IconButton(
              key: Key('any_chart_delete_profile_${profile.id}'),
              tooltip: l10n.anyChartDeleteProfile,
              icon: Icon(
                LucideIcons.trash,
                size: 16,
                color: theme.colorScheme.error.withValues(alpha: 0.85),
              ),
              onPressed: () {
                HapticFeedbackService.instance.lightImpact();
                onAction(AnyChartDeleteProfileAction(profile.id));
              },
            ),
          ],
        ),
      ),
    );
  }
}
