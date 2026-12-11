// lib/features/supplements/presentation/supplement_hub_screen.dart
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../domain/repositories/supplement_repository.dart';
import '../data/supplement_repository_impl.dart';
import '../data/sources/supplement_local_data_source.dart';
import '../../../generated/app_localizations.dart';
import '../domain/models/supplement.dart';
import 'create_supplement_screen.dart';
import '../catalog/supplement_catalog_screen.dart';
import '../catalog/supplement_catalog.dart';
import '../../../util/design_constants.dart';
import '../../../util/supplement_l10n.dart';
import '../../../widgets/common/glass_fab.dart';
import '../../../widgets/common/card_morph_route.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../../widgets/common/seamless_loading_overlay.dart';
import '../../../widgets/common/summary_card.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../widgets/common/glass_actionable_card.dart';
import '../../../widgets/common/morph_source.dart';

import 'dart:async';

import '../../../services/telemetry/telemetry_service.dart';

/// A screen for managing the catalog of available supplements (Supplement Hub).
class SupplementHubScreen extends StatefulWidget {
  final SupplementRepository? repository;
  final SupplementCatalog? catalog;

  const SupplementHubScreen({super.key, this.repository, this.catalog});

  @override
  State<SupplementHubScreen> createState() => _SupplementHubScreenState();
}

class _SupplementHubScreenState extends State<SupplementHubScreen> {
  late final SupplementRepository _repository =
      widget.repository ??
      SupplementRepositoryImpl(
        localDataSource: SupplementLocalDataSource.instance,
      );
  bool _isLoading = true;
  bool _isFabHidden = false;
  List<Supplement> _supplements = const [];
  List<Supplement> _removed = const [];

  @override
  void initState() {
    super.initState();
    unawaited(
      TelemetryService.instance.trackScreenView(
        screenName: ScreenName.supplementsOverview,
      ),
    );
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final list = await _repository.getAllSupplements();
    if (!mounted) return;

    final sortedList = list.where((s) => s.isInOverview).toList()
      ..sort((a, b) {
        if (a.isTracked != b.isTracked) {
          return a.isTracked ? -1 : 1;
        }
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });

    setState(() {
      _supplements = sortedList;
      _removed = list.where((s) => !s.isInOverview).toList();
      _isLoading = false;
    });
  }

  Future<void> _navigateToEdit(
    Supplement s, {
    BuildContext? sourceContext,
    WidgetBuilder? sourceBuilder,
    MorphSourceVisibilityCallback? onSourceVisibilityChanged,
  }) async {
    final changed = await Navigator.of(context).push<bool>(
      CardMorphRoute(
        sourceContext: sourceContext,
        sourceBuilder: sourceBuilder,
        onSourceVisibilityChanged: onSourceVisibilityChanged,
        builder: (_) => CreateSupplementScreen(
          supplementToEdit: s,
          repository: _repository,
        ),
      ),
    );
    if (changed == true) _load();
  }

  Future<void> _remove(Supplement supplement) async {
    try {
      await _repository.updateSupplement(supplement.withOverview(false));
      if (!mounted) return;
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.suppRemoved)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.operationNotAllowed),
          ),
        );
      }
    }
  }

  Future<void> _restore(Supplement supplement) async {
    try {
      await _repository.updateSupplement(supplement.withOverview(true));
      if (mounted) await _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.operationNotAllowed),
          ),
        );
      }
    }
  }

  Future<void> _openCatalogDetails(
    Supplement supplement, {
    BuildContext? sourceContext,
    WidgetBuilder? sourceBuilder,
    MorphSourceVisibilityCallback? onSourceVisibilityChanged,
  }) async {
    try {
      final catalog = widget.catalog ?? SupplementCatalog();
      final entries = await catalog.entries(
        language: Localizations.localeOf(context).languageCode,
      );
      final matches = entries.where(
        (entry) =>
            supplement.code == entry.code ||
            (entry.id == 'caffeine' && supplement.isCaffeine) ||
            (entry.id == 'creatine-monohydrate' && supplement.isCreatine),
      );
      if (!mounted || (sourceContext != null && !sourceContext.mounted)) return;
      if (matches.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.suppCatalogError),
          ),
        );
        await _navigateToEdit(supplement);
        return;
      }
      await Navigator.of(context).push(
        CardMorphRoute(
          sourceContext: sourceContext,
          sourceBuilder: sourceBuilder,
          onSourceVisibilityChanged: onSourceVisibilityChanged,
          builder: (_) => SupplementCatalogDetailScreen(
            item: matches.first,
            catalog: catalog,
            repository: _repository,
          ),
        ),
      );
      if (mounted) _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.suppCatalogError)),
      );
      await _navigateToEdit(supplement);
    }
  }

  String _scheduleSummary(Supplement s, AppLocalizations l) {
    final schedule = s.schedule;
    switch (schedule.kind) {
      case 'weekdays':
        final locale = Localizations.localeOf(context).toString();
        return List.generate(7, (i) => i)
            .where((i) => (schedule.weekdays & (1 << i)) != 0)
            .map((i) => DateFormat.E(locale).format(DateTime(2024, 1, 1 + i)))
            .join(', ');
      case 'interval':
        final start = schedule.startDate;
        final locale = Localizations.localeOf(context).toString();
        return '${l.suppScheduleEveryDays}: ${schedule.intervalDays}'
            '${start == null ? '' : ' · ${l.suppScheduleStartDate}: ${DateFormat.yMd(locale).format(start)}'}';
      case 'as_needed':
        return l.suppScheduleAsNeeded;
      default:
        return l.suppScheduleDaily;
    }
  }

  Widget _tile(Supplement s, AppLocalizations l10n) {
    final isBuiltin = s.isBuiltin || s.isCaffeine;
    final title = localizeSupplementName(s, l10n);

    return MorphSourceScope(
      builder: (context, setHidden) => Builder(
        builder: (cardCtx) {
          // `late` because the tile's own onTap hands this widget back to the
          // morph route as the source copy to fly with.
          late final Widget content;
          content = SummaryCard(
            margin: const EdgeInsets.symmetric(
              vertical: DesignConstants.spacingXS,
            ),
            padding: EdgeInsets.zero,
            child: ListTile(
              contentPadding: const EdgeInsetsDirectional.only(
                start: DesignConstants.cardPaddingInternal,
                end: DesignConstants.spacingS,
              ),
              minTileHeight: 64,
              minVerticalPadding: DesignConstants.spacingS,
              leading: SizedBox(
                height: double.infinity,
                child: Icon(
                  s.isTracked ? LucideIcons.circle_check : LucideIcons.circle,
                  color: s.isTracked ? Colors.green : Colors.grey,
                ),
              ),
              title: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title),
                  if (!s.isCaffeine ||
                      s.dailyGoal != null ||
                      s.dailyLimit != null)
                    Text(
                      [
                        if (!s.isCaffeine) _scheduleSummary(s, l10n),
                        if (!s.isCaffeine &&
                            s.dailyGoal == null &&
                            s.defaultDose > 0)
                          '${s.defaultDose} ${s.unit}',
                        if (s.dailyGoal != null)
                          '${l10n.suppOverviewGoal}: ${s.dailyGoal} ${s.unit}',
                        if (s.dailyLimit != null)
                          '${l10n.suppOverviewLimit}: ${s.dailyLimit} ${s.unit}',
                      ].join('  •  '),
                      style:
                          ListTileTheme.of(context).subtitleTextStyle ??
                          Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                    ),
                ],
              ),
              trailing: const Icon(LucideIcons.chevron_right),
              onTap: () {
                if (s.isCaffeine ||
                    s.isCreatine ||
                    (s.code?.startsWith('opensupplementdb:') ?? false)) {
                  _openCatalogDetails(
                    s,
                    sourceContext: cardCtx,
                    sourceBuilder: (_) => content,
                    onSourceVisibilityChanged: setHidden,
                  );
                } else {
                  _navigateToEdit(
                    s,
                    sourceContext: cardCtx,
                    sourceBuilder: (_) => content,
                    onSourceVisibilityChanged: setHidden,
                  );
                }
              },
            ),
          );

          if (isBuiltin) return content;

          return GlassActionableCard(
            dismissibleKey: Key('supp_${s.id}'),
            onEdit: () => _navigateToEdit(
              s,
              sourceContext: cardCtx,
              sourceBuilder: (_) => content,
              onSourceVisibilityChanged: setHidden,
            ),
            onDelete: () => _remove(s),
            deleteLabel: l10n.suppRemove,
            confirmDelete: () async => true,
            child: content,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final double topPadding =
        MediaQuery.of(context).padding.top + kToolbarHeight;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlobalAppBar(title: l10n.supplementTrackerTitle),
      body: Stack(
        children: [
          SeamlessLoadingOverlay(
            isLoading: _isLoading,
            isEmpty: _supplements.isEmpty,
            extendBodyBehindAppBar: true,
            child: RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: DesignConstants.cardPadding.copyWith(
                  top: DesignConstants.cardPadding.top + topPadding,
                  bottom: DesignConstants.cardPadding.bottom + 80.0,
                ),
                children: [
                  if (_supplements.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16.0),
                      child: Text(
                        l10n.emptySupplements,
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    ..._supplements.map((s) => _tile(s, l10n)),
                  if (_removed.isNotEmpty)
                    SummaryCard(
                      padding: EdgeInsets.zero,
                      child: ExpansionTile(
                        title: Text(l10n.suppRemovedItems),
                        children: [
                          for (final item in _removed)
                            ListTile(
                              title: Text(localizeSupplementName(item, l10n)),
                              trailing: TextButton(
                                onPressed: () => _restore(item),
                                child: Text(l10n.suppRestore),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: DesignConstants.bottomVignetteHeight,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: DesignConstants.bottomVignetteGradient(
                    Theme.of(context).brightness == Brightness.dark,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Opacity(
        opacity: _isFabHidden ? 0.0 : 1.0,
        child: IgnorePointer(
          ignoring: _isFabHidden,
          child: Builder(
            builder: (fabCtx) {
              Widget buildFab({VoidCallback? onPressed}) => GlassFab(
                label: l10n.suppExplorerTitle,
                onPressed: onPressed ?? () {},
              );

              return GlassFab(
                label: l10n.suppExplorerTitle,
                onPressed: () async {
                  await Navigator.of(context).push<bool>(
                    CardMorphRoute(
                      sourceContext: fabCtx,
                      sourceBorderRadius: 28.0,
                      sourceBuilder: (_) => buildFab(),
                      onSourceVisibilityChanged: (hidden) {
                        if (mounted) setState(() => _isFabHidden = hidden);
                      },
                      builder: (context) => SupplementCatalogScreen(
                        repository: _repository,
                        catalog: widget.catalog,
                      ),
                    ),
                  );
                  if (mounted) _load();
                },
              );
            },
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
