import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../generated/app_localizations.dart';
import '../../../../services/unit_service.dart';
import '../../../../util/design_constants.dart';
import '../../../../widgets/common/empty_states/card_empty_state_overlay.dart';
import '../../../../widgets/common/summary_card.dart';
import '../../../../widgets/common/value_summary_card.dart';
import '../../../statistics/data/any_chart/any_chart_data_repository.dart';
import '../../../statistics/data/any_chart/any_chart_metric_catalog.dart';
import '../../../statistics/domain/any_chart/any_chart_models.dart';
import '../../../statistics/domain/any_chart/any_chart_profile_repository.dart';
import '../../../statistics/domain/timeframe_block.dart';
import '../../../statistics/presentation/any_chart/any_chart_canvas.dart';
import '../../../statistics/presentation/any_chart/any_chart_l10n.dart';
import 'analytics_card_base.dart';

/// Statistics Hub preview card for Any-Chart showing the active comparison
/// profile over the last 30 days, matching [BodyMetricsSectionCard] styling.
class AnyChartSectionCard extends StatefulWidget {
  const AnyChartSectionCard({
    super.key,
    required this.onTap,
    this.rangeLabel,
    this.refreshToken = 0,
    this.dataRepository,
    this.profileRepository,
    this.initialProfile,
    this.initialComparison,
  });

  final VoidCallback onTap;
  final String? rangeLabel;
  final int refreshToken;
  final AnyChartDataRepository? dataRepository;
  final AnyChartProfileRepository? profileRepository;
  final AnyChartProfile? initialProfile;
  final AnyChartComparisonResult? initialComparison;

  @override
  State<AnyChartSectionCard> createState() => _AnyChartSectionCardState();
}

class _AnyChartSectionCardState extends State<AnyChartSectionCard> {
  late final AnyChartDataRepository _dataRepository =
      widget.dataRepository ?? AnyChartDataRepository();
  late final AnyChartProfileRepository _profileRepository =
      widget.profileRepository ?? AnyChartProfileRepository();

  AnyChartProfile? _profile;
  AnyChartComparisonResult? _comparison;
  bool _isLoading = true;
  int _loadGeneration = 0;
  String? _lastLanguageCode;

  @override
  void initState() {
    super.initState();
    if (widget.initialProfile != null && widget.initialComparison != null) {
      _profile = widget.initialProfile;
      _comparison = widget.initialComparison;
      _isLoading = false;
    }
    AnyChartProfileRepository.revision.addListener(_onProfileRevisionChanged);
  }

  @override
  void dispose() {
    AnyChartProfileRepository.revision.removeListener(_onProfileRevisionChanged);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = Localizations.localeOf(context).languageCode;
    if (_lastLanguageCode != lang) {
      _lastLanguageCode = lang;
      if (widget.initialComparison == null) {
        unawaited(_load(lang));
      }
    }
  }

  @override
  void didUpdateWidget(AnyChartSectionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken &&
        widget.initialComparison == null) {
      unawaited(_load(_lastLanguageCode ?? 'en'));
    }
  }

  void _onProfileRevisionChanged() {
    if (!mounted || widget.initialComparison != null) return;
    unawaited(_load(_lastLanguageCode ?? 'en'));
  }

  Future<void> _load(String languageCode) async {
    final generation = ++_loadGeneration;
    if (_comparison == null) {
      setState(() => _isLoading = true);
    }
    try {
      final profileState = await _profileRepository.load();
      final active = profileState.activeProfile;
      final range = TimeframeBlock.month.getRollingBounds();
      final result = await _dataRepository.loadComparison(
        profile: active,
        range: range,
        languageCode: languageCode,
      );
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _profile = active;
        _comparison = result;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final units = Provider.of<UnitService>(context);
    final locale = Localizations.localeOf(context).toString();
    final theme = Theme.of(context);

    final activeProfile =
        _profile ?? AnyChartProfileRepository.defaultProfiles().first;
    final fallbackPrimary =
        AnyChartMetricCatalog.builtInById(activeProfile.primaryMetricId) ??
        AnyChartMetricDescriptor.fallback(activeProfile.primaryMetricId);
    final fallbackSecondary = activeProfile.secondaryMetricId == null
        ? null
        : (AnyChartMetricCatalog.builtInById(activeProfile.secondaryMetricId!) ??
              AnyChartMetricDescriptor.fallback(
                activeProfile.secondaryMetricId!,
              ));

    final isInitialLoading = _isLoading && _comparison == null;
    final isEmpty = !_isLoading && !(_comparison?.hasAnyData ?? false);
    final displayComparison = (isInitialLoading || isEmpty || _comparison == null)
        ? AnyChartComparisonResult.mockPreview(
            range: TimeframeBlock.month.getRollingBounds(),
            primaryDescriptor: fallbackPrimary,
            secondaryDescriptor: fallbackSecondary,
            secondaryLagDays: activeProfile.secondaryLagDays,
            smoothingEnabled: activeProfile.smoothingEnabled,
          )
        : _comparison!;

    final primary = displayComparison.primary;
    final secondary = displayComparison.secondary;
    final colors = AnyChartL10n.resolveSeriesColors(
      context,
      primary.descriptor,
      secondary?.descriptor,
    );

    final primaryLabel = AnyChartL10n.metricLabel(l10n, primary.descriptor);
    final primaryValue = AnyChartL10n.formatValue(
      primary.stats.average,
      primary.descriptor,
      units,
      locale: locale,
    );

    final secondaryLabel = secondary == null
        ? l10n.anyChartLatestLabel
        : AnyChartL10n.metricLabel(l10n, secondary.descriptor);
    final secondaryValue = secondary == null
        ? AnyChartL10n.formatValue(
            primary.stats.latest,
            primary.descriptor,
            units,
            locale: locale,
          )
        : AnyChartL10n.formatValue(
            secondary.stats.average,
            secondary.descriptor,
            units,
            locale: locale,
          );

    Widget bodyContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ValueSummaryCard(
                  label: primaryLabel,
                  value: primaryValue,
                  valueColor: colors.primary,
                  disableShadow: true,
                  useSecondarySurface: true,
                ),
              ),
              const SizedBox(width: DesignConstants.spacingS),
              Expanded(
                child: ValueSummaryCard(
                  label: secondaryLabel,
                  value: secondaryValue,
                  valueColor: secondary == null ? null : colors.secondary,
                  disableShadow: true,
                  useSecondarySurface: true,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: DesignConstants.spacingM),
        SizedBox(
          height: 80,
          child: AnyChartCanvas(
            comparison: displayComparison,
            viewMode: activeProfile.viewMode,
            primaryStyle: activeProfile.primaryStyle,
            secondaryStyle: activeProfile.secondaryStyle,
            compact: true,
          ),
        ),
        const SizedBox(height: DesignConstants.spacingS),
        Wrap(
          spacing: DesignConstants.spacingM,
          runSpacing: DesignConstants.spacingXS,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _legendDot(
              context,
              color: colors.primary,
              label: primaryLabel,
              isCircle: true,
            ),
            if (secondary != null)
              _legendDot(
                context,
                color: colors.secondary,
                label: AnyChartL10n.metricLabel(l10n, secondary.descriptor),
                isCircle: false,
              ),
          ],
        ),
      ],
    );

    if (isEmpty) {
      bodyContent = CardEmptyStateOverlay(
        isEmpty: true,
        message: l10n.anyChartEmptyStateHint,
        borderRadius: BorderRadius.circular(DesignConstants.borderRadiusM),
        child: bodyContent,
      );
    } else if (isInitialLoading) {
      bodyContent = Skeletonizer(
        enabled: true,
        child: IgnorePointer(child: bodyContent),
      );
    }

    final profileChip = AnyChartL10n.profileName(l10n, activeProfile);
    final headerChip = widget.rangeLabel == null
        ? profileChip
        : '$profileChip · ${widget.rangeLabel}';

    return SummaryCard(
      key: const Key('statistics_any_chart_card'),
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      onTap: widget.onTap,
      child: Padding(
        padding: const EdgeInsets.all(DesignConstants.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnalyticsCardBase.buildHeaderWithChevron(
              context,
              label: l10n.anyChartTitle,
              chipText: headerChip,
            ),
            const SizedBox(height: DesignConstants.spacingM),
            bodyContent,
            if (!isEmpty && !isInitialLoading && activeProfile.secondaryLagDays != 0)
              Padding(
                padding: const EdgeInsets.only(top: DesignConstants.spacingXS),
                child: Text(
                  l10n.anyChartLagChip(
                    AnyChartL10n.formatLagOffset(activeProfile.secondaryLagDays),
                  ),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _legendDot(
    BuildContext context, {
    required Color color,
    required String label,
    required bool isCircle,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: isCircle ? null : BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}
