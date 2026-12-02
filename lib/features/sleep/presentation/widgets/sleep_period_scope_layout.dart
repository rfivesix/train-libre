import 'package:material_ui/material_ui.dart';

import '../../../../util/timeframe_label_formatter.dart';

import 'package:intl/intl.dart';

import '../../../../generated/app_localizations.dart';
import '../../../../util/design_constants.dart';
import '../../../../widgets/common/common.dart';
import '../../../../widgets/common/global_app_bar.dart';
import '../../../../widgets/common/period_page_view.dart';
import '../../../../widgets/common/algorithm_info_sheet.dart';
import '../../../../widgets/common/platform_adaptive_pickers.dart'
    as adaptive_pickers;
import '../../../statistics/domain/timeframe_block.dart';

enum SleepPeriodScope { day, week, month }

extension SleepPeriodScopeTimeframe on SleepPeriodScope {
  TimeframeBlock get block {
    switch (this) {
      case SleepPeriodScope.day:
        return TimeframeBlock.day;
      case SleepPeriodScope.week:
        return TimeframeBlock.week;
      case SleepPeriodScope.month:
        return TimeframeBlock.month;
    }
  }
}

class SleepPeriodScopeLayout extends StatelessWidget {
  const SleepPeriodScopeLayout({
    super.key,
    required this.appBarTitle,
    required this.selectedScope,
    required this.anchorDate,
    this.isRolling = false,
    required this.onScopeChanged,
    required this.onShiftPeriod,
    required this.onAnchorChanged,
    required this.child,
    this.paged = false,
  });

  final String appBarTitle;
  final SleepPeriodScope selectedScope;
  final DateTime anchorDate;
  final bool isRolling;
  final ValueChanged<SleepPeriodScope> onScopeChanged;
  final ValueChanged<int> onShiftPeriod;
  final ValueChanged<adaptive_pickers.TimeframeSelection> onAnchorChanged;
  final Widget child;
  final bool paged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final timeframeFilter = TimeRangeFilter(
      ranges: [l10n.sleepScopeDay, l10n.sleepScopeWeek, l10n.sleepScopeMonth],
      selectedIndex: selectedScope.index,
      onSelected: (index) => onScopeChanged(SleepPeriodScope.values[index]),
      onPrevious: () => onShiftPeriod(-1),
      onNext: () => onShiftPeriod(1),
      displayDate: isRolling
          ? TimeframeLabelFormatter.formatRolling(selectedScope.block, l10n)
          : _periodLabel(localeCode),
      onTapDateDisplay: () async {
        final selected = await adaptive_pickers.showAdaptiveTimeframePicker(
          context: context,
          activeBlock: selectedScope.block,
          initialAnchor: anchorDate,
          earliestAvailableDay: DateTime(2020),
          supportRolling: false,
        );
        if (selected != null) {
          onAnchorChanged(selected);
        }
      },
      nextEnabled: isRolling
          ? false
          : selectedScope.block
                .getBounds(anchorDate, DateTime(2020))
                .end
                .isBefore(DateTime.now()),
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlobalAppBar(
        title: appBarTitle,
        actions: [
          AlgorithmInfoButton(
            title: l10n.infoSleepTitle,
            explanation: l10n.infoSleepExplanation,
            keyPoints: l10n.infoSleepKeyPoints.split('\n'),
            technicalTitle: l10n.infoSleepTechnicalTitle,
            technicalExplanation: l10n.infoSleepTechnicalExplanation,
            markdownAssetPath: 'documentation/features/sleep_scoring_engine.md',
            citationUrl: 'https://trainlibre.com/docs/features/sleep-scoring-engine/#evidence',
            iconColor: Theme.of(context).colorScheme.onSurface,
          ),
        ],
        bottom: timeframeFilter,
      ),
      body: paged ? child : SleepPeriodContent(child: child),
    );
  }

  String _periodLabel(String localeCode) {
    final normalized = DateTime(
      anchorDate.year,
      anchorDate.month,
      anchorDate.day,
    );
    switch (selectedScope) {
      case SleepPeriodScope.day:
        return DateFormat.yMMMd(localeCode).format(normalized);
      case SleepPeriodScope.week:
        final start = normalized.subtract(
          Duration(days: normalized.weekday - DateTime.monday),
        );
        final end = start.add(const Duration(days: 6));
        return '${DateFormat.MMMd(localeCode).format(start)} - ${DateFormat.MMMd(localeCode).format(end)}';
      case SleepPeriodScope.month:
        return DateFormat.yMMMM(localeCode)
            .format(DateTime(normalized.year, normalized.month, 1));
    }
  }
}

/// Scrolls one period below the stationary navigation bar.
class SleepPeriodContent extends StatelessWidget {
  const SleepPeriodContent({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Scaffold supplies the full app-bar height in the body media padding
    // when extendBodyBehindAppBar is enabled, including the system inset.
    final topPadding = MediaQuery.paddingOf(context).top;
    return ListView(
      controller: PeriodScrollController.maybeOf(context),
      padding: DesignConstants.cardPadding.copyWith(
        top: DesignConstants.cardPadding.top + topPadding + 16,
        left: 0,
        right: 0,
      ),
      children: [
        const SizedBox(height: DesignConstants.spacingS),
        child,
      ],
    );
  }
}
