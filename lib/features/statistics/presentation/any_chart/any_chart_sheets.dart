import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../generated/app_localizations.dart';
import '../../../../services/haptic_feedback_service.dart';
import '../../../../services/unit_service.dart';
import '../../../../util/design_constants.dart';
import '../../../../widgets/common/app_button.dart';
import '../../../../widgets/common/app_segmented_control.dart';
import '../../../../widgets/common/app_section_header.dart';
import '../../../../widgets/common/app_settings_row.dart';
import '../../../../widgets/common/swipe_action_background.dart';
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
    applySafeAreaBottom: false,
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

    final filtered = widget.catalog
        .where((m) {
          if (_selectedCategory != null && m.category != _selectedCategory) {
            return false;
          }
          if (_onlyWithData && !m.hasRecordedData) {
            return false;
          }
          if (query.isEmpty) return true;
          final label = AnyChartL10n.metricLabel(l10n, m).toLowerCase();
          final cat = AnyChartL10n.categoryLabel(
            l10n,
            m.category,
          ).toLowerCase();
          final unit = m.unitSuffix(units).toLowerCase();
          return label.contains(query) ||
              cat.contains(query) ||
              unit.contains(query) ||
              m.id.toLowerCase().contains(query);
        })
        .toList(growable: false);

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

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              if (hasAnyRecorded) ...[
                FilterChip(
                  selectedColor: theme.colorScheme.primary,
                  checkmarkColor: theme.colorScheme.onPrimary,
                  labelStyle: theme.textTheme.labelLarge?.copyWith(
                    color: _onlyWithData
                        ? theme.colorScheme.onPrimary
                        : theme.colorScheme.onSurface,
                  ),
                  label: Text(l10n.anyChartOnlyWithData),
                  selected: _onlyWithData,
                  onSelected: (value) => setState(() => _onlyWithData = value),
                ),
                const SizedBox(height: 22, child: VerticalDivider(width: 20)),
              ],
              for (final cat in <AnyChartMetricCategory?>[
                null,
                ...availableCategories,
              ])
                Padding(
                  padding: const EdgeInsets.only(
                    right: DesignConstants.spacingS,
                  ),
                  child: ChoiceChip(
                    selectedColor: theme.colorScheme.primary,
                    labelStyle: theme.textTheme.labelLarge?.copyWith(
                      color: cat == _selectedCategory
                          ? theme.colorScheme.onPrimary
                          : theme.colorScheme.onSurface,
                    ),
                    label: Text(
                      cat == null
                          ? l10n.anyChartCategoryAll
                          : AnyChartL10n.categoryLabel(l10n, cat),
                    ),
                    selected: cat == _selectedCategory,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            key: ValueKey((_selectedCategory, _onlyWithData, query)),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.only(
              bottom:
                  MediaQuery.viewPaddingOf(context).bottom +
                  DesignConstants.spacingL,
            ),
            children: [
              if (widget.allowClear && widget.selectedMetricId != null) ...[
                AppSettingsRow(
                  title: l10n.anyChartRemoveSecondMetric,
                  leading: const Icon(LucideIcons.circle_minus),
                  onTap: () => widget.onPick(anyChartClearSecondarySentinel),
                ),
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
                    AppSectionHeader(
                      title: AnyChartL10n.categoryLabel(l10n, cat),
                    ),
                    for (final metric in grouped[cat]!)
                      _metricRow(l10n, units, metric),
                  ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _metricRow(
    AppLocalizations l10n,
    UnitService units,
    AnyChartMetricDescriptor metric,
  ) {
    final selected = metric.id == widget.selectedMetricId;
    final other = metric.id == widget.otherSelectedMetricId;
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      child: AppSettingsRow(
        key: Key('any_chart_metric_row_${metric.id}'),
        title: AnyChartL10n.metricLabel(l10n, metric),
        leading: Icon(metric.icon, size: 21, color: metric.defaultAccentColor),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              metric.unitSuffix(units),
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 22,
              child: selected
                  ? Icon(LucideIcons.check, color: colors.primary, size: 20)
                  : other
                  ? Icon(
                      LucideIcons.arrow_left_right,
                      color: colors.onSurfaceVariant,
                      size: 18,
                    )
                  : null,
            ),
          ],
        ),
        onTap: () {
          HapticFeedbackService.instance.selectionFeedback();
          widget.onPick(metric.id);
        },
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
    final profile = widget.initialProfile;
    // Keep older global line/bar presets editable as per-metric choices.
    AnyChartSeriesStyle effective(AnyChartSeriesStyle style) {
      if (style != AnyChartSeriesStyle.auto) return style;
      return switch (profile.viewMode) {
        AnyChartViewMode.line => AnyChartSeriesStyle.line,
        AnyChartViewMode.bar => AnyChartSeriesStyle.bar,
        _ => style,
      };
    }

    _draft = profile.copyWith(
      viewMode:
          profile.viewMode == AnyChartViewMode.scatter &&
              widget.secondaryLabel != null
          ? AnyChartViewMode.scatter
          : AnyChartViewMode.auto,
      primaryStyle: effective(profile.primaryStyle),
      secondaryStyle: effective(profile.secondaryStyle),
    );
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

    final scatter = _draft.viewMode == AnyChartViewMode.scatter;
    Widget stylePicker(
      String label,
      AnyChartSeriesStyle current,
      ValueChanged<AnyChartSeriesStyle> change,
    ) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: DesignConstants.spacingM),
        AppSectionHeader(title: label),
        AppSegmentedControl<AnyChartSeriesStyle>(
          groupValue: current,
          children: {
            for (final style in AnyChartSeriesStyle.values)
              style: AnyChartL10n.seriesStyleLabel(l10n, style),
          },
          onValueChanged: change,
        ),
      ],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasSecondary)
          AppSegmentedControl<AnyChartViewMode>(
            groupValue: _draft.viewMode,
            children: {
              AnyChartViewMode.auto: l10n.anyChartTimeline,
              AnyChartViewMode.scatter: l10n.anyChartModeScatter,
            },
            onValueChanged: (mode) => _update(_draft.copyWith(viewMode: mode)),
          ),
        if (!scatter) ...[
          stylePicker(
            widget.primaryLabel,
            _draft.primaryStyle,
            (style) => _update(_draft.copyWith(primaryStyle: style)),
          ),
          if (hasSecondary)
            stylePicker(
              widget.secondaryLabel!,
              _draft.secondaryStyle,
              (style) => _update(_draft.copyWith(secondaryStyle: style)),
            ),
          if (_draft.primaryStyle == AnyChartSeriesStyle.area ||
              (hasSecondary &&
                  _draft.secondaryStyle == AnyChartSeriesStyle.area))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.anyChartAreaHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
        if (hasSecondary) ...[
          const SizedBox(height: DesignConstants.spacingM),
          AppSectionHeader(title: l10n.anyChartLagTitle),
          AppSegmentedControl<int>(
            groupValue: _draft.secondaryLagDays,
            children: const {-1: '−1', 0: '0', 1: '+1', 2: '+2'},
            onValueChanged: (lag) =>
                _update(_draft.copyWith(secondaryLagDays: lag)),
          ),
          if (_draft.secondaryLagDays != 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.anyChartLagSubtitle(
                  AnyChartL10n.formatLagOffset(_draft.secondaryLagDays),
                ),
                style: theme.textTheme.bodySmall,
              ),
            ),
        ],
        if (!scatter) ...[
          const SizedBox(height: DesignConstants.spacingS),
          AppSettingsRow.switchTile(
            title: l10n.anyChartSmoothingTitle,
            subtitle: l10n.anyChartSmoothingSubtitle,
            value: _draft.smoothingEnabled,
            onChanged: (value) =>
                _update(_draft.copyWith(smoothingEnabled: value)),
          ),
          AppSettingsRow.switchTile(
            title: l10n.anyChartShowPointsTitle,
            value: _draft.showDataPoints,
            onChanged: (value) =>
                _update(_draft.copyWith(showDataPoints: value)),
          ),
        ],
        const SizedBox(height: DesignConstants.spacingM),
        AppButton.primary(
          label: l10n.doneButtonLabel,
          onPressed: widget.onDone,
        ),
      ],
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
        for (final profile in state.profiles)
          _buildProfileRow(context, l10n, profile),
        const SizedBox(height: DesignConstants.spacingM),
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

    void remove() {
      HapticFeedbackService.instance.lightImpact();
      onAction(AnyChartDeleteProfileAction(profile.id));
    }

    return Dismissible(
      key: Key('any_chart_swipe_${profile.id}'),
      direction: DismissDirection.endToStart,
      background: SwipeActionBackground(
        color: theme.colorScheme.error,
        icon: LucideIcons.trash,
        alignment: Alignment.centerRight,
      ),
      confirmDismiss: (_) async {
        remove();
        // The route owns the list and closes with the action.
        return false;
      },
      child: AppSettingsRow(
        key: Key('any_chart_profile_row_${profile.id}'),
        title: displayName,
        subtitle: subtitle,
        leading: Icon(
          isActive ? LucideIcons.circle_check : LucideIcons.circle,
          size: 20,
          color: isActive
              ? theme.colorScheme.primary
              : theme.colorScheme.outline,
        ),
        onTap: () {
          HapticFeedbackService.instance.selectionFeedback();
          onAction(AnyChartSelectProfileAction(profile.id));
        },
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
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
                  onConfirm: (newName) => onAction(
                    AnyChartRenameProfileAction(profile.id, newName),
                  ),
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
              onPressed: remove,
            ),
          ],
        ),
      ),
    );
  }
}
