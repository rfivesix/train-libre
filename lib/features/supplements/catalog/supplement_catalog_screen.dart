import 'supplement_advice.dart';

import 'dart:async';

import 'package:intl/intl.dart';

import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../generated/app_localizations.dart';
import '../../../util/design_constants.dart';
import '../../../util/util_convert.dart';
import '../../../widgets/common/app_section_header.dart';
import '../../../widgets/common/card_morph_route.dart';
import '../../../widgets/common/glass_fab.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../../widgets/common/morph_source.dart';
import '../../../widgets/common/summary_card.dart';
import '../../../widgets/common/app_scrollbar.dart';
import '../../../widgets/common/glass_actionable_card.dart';
import '../../../util/supplement_l10n.dart';
import '../../../widgets/common/platform_adaptive_dropdown.dart';
import '../../app/presentation/widgets/glass_bottom_menu.dart';
import '../../profile/data/sources/profile_local_data_source.dart';
import '../domain/models/supplement.dart';
import '../domain/models/supplement_schedule.dart';
import '../domain/repositories/supplement_repository.dart';
import '../presentation/create_supplement_screen.dart';
import 'supplement_catalog.dart';
import 'supplement_recommendation.dart';

bool _matches(CatalogSubstance item, Supplement s) =>
    s.code == item.code ||
    (item.id == 'caffeine' && s.isCaffeine) ||
    (item.id == 'creatine-monohydrate' && s.isCreatine);

String _label(String text) => text
    .split('_')
    .map(
      (part) =>
          part.isEmpty ? '' : '${part[0].toUpperCase()}${part.substring(1)}',
    )
    .join(' ');

String _displayLabel(BuildContext context, String value) {
  const german = <String, String>{
    'dietary_supplement': 'Nahrungsergänzung',
    'nutrient': 'Nährstoff',
    'amino_acid': 'Aminosäure',
    'vitamin': 'Vitamin',
    'mineral': 'Mineralstoff',
    'botanical': 'Pflanzenstoff',
    'investigational': 'Prüfsubstanz',
    'other': 'Sonstiges',
    'drug': 'Arzneimittel',
    'hormone': 'Hormon',
    'peptide': 'Peptid',
    'performance_enhancing_drug': 'Leistungssteigernder Stoff',
    'prescription_drug': 'Verschreibungspflichtig',
    'anabolic_agent': 'Anaboler Wirkstoff',
    'stimulant': 'Stimulans',
    'prohibited': 'Verboten',
    'permitted': 'Erlaubt',
    'restricted': 'Eingeschränkt',
    'conditional': 'Bedingt',
    'not_listed': 'Nicht gelistet',
    'unknown': 'Unbekannt',
    'not_assessed': 'Nicht bewertet',
    'sport': 'Sportregel',
    'law': 'Gesetz',
    'medical_approval': 'Medizinische Zulassung',
  };
  return Localizations.localeOf(context).languageCode == 'de'
      ? german[value] ?? _label(value)
      : _label(value);
}

String _timeStatus(Map<String, dynamic> record, AppLocalizations l) {
  final start = DateTime.tryParse(record['effective_date']?.toString() ?? '');
  final end = DateTime.tryParse(record['expires_at']?.toString() ?? '');
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  if (start != null && start.isAfter(today)) return l.suppFuture;
  if (end != null && end.isBefore(today)) return l.suppExpired;
  return start == null ? l.suppUnknown : l.suppCurrent;
}

Future<SupplementRecommendation?> _resolveRecommendation(
  BuildContext context,
  CatalogSubstance item,
) async {
  final jurisdictions = SupplementRecommendation.availableJurisdictions(
    item.substance,
  );
  SupplementRecommendation? recommendation;
  if (jurisdictions.isNotEmpty) {
    final l = AppLocalizations.of(context)!;
    String? country;
    var adult = false;
    final chosen = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, update) => AlertDialog(
          title: Text(l.suppRecommendationRegion),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l.suppRecommendationRegionHelp),
              DropdownButton<String>(
                value: country,
                isExpanded: true,
                hint: Text(l.suppRecommendationRegion),
                items: jurisdictions
                    .map(
                      (code) =>
                          DropdownMenuItem(value: code, child: Text(code)),
                    )
                    .toList(),
                onChanged: (value) => update(() => country = value),
              ),
              CheckboxListTile(
                value: adult,
                title: Text(l.suppRecommendationAdult),
                onChanged: (value) => update(() => adult = value ?? false),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l.cancel),
            ),
            TextButton(
              onPressed: country == null
                  ? null
                  : () => Navigator.pop(dialogContext, true),
              child: Text(l.confirm),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return null;
    if (chosen == true) {
      final weight = await ProfileLocalDataSource.instance
          .getLatestWeightBefore(DateTime.now());
      if (!context.mounted) return null;
      recommendation = SupplementRecommendation.resolve(
        substance: item.substance,
        jurisdiction: country,
        weightKg: weight,
        confirmedAdult: adult,
      );
    }
  }
  return recommendation;
}

class SupplementCatalogScreen extends StatefulWidget {
  const SupplementCatalogScreen({
    super.key,
    required this.repository,
    this.catalog,
  });
  final SupplementRepository repository;
  final SupplementCatalog? catalog;
  @override
  State<SupplementCatalogScreen> createState() =>
      _SupplementCatalogScreenState();
}

class _SupplementCatalogScreenState extends State<SupplementCatalogScreen> {
  late final catalog = widget.catalog ?? SupplementCatalog();
  late Future<List<CatalogSubstance>> entries;
  List<Supplement> personal = [];
  String query = '', language = 'en';
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  String? category = 'dietary_supplement';
  String? authority, status;
  bool? added;
  bool _fabHidden = false;

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(_searchFocusChanged);
    entries = catalog.entries();
    unawaited(_loadPersonal());
    unawaited(_refresh());
  }

  void _searchFocusChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _searchFocus.removeListener(_searchFocusChanged);
    _searchFocus.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final current = Localizations.localeOf(context).languageCode;
    if (language != current) {
      language = current;
      entries = catalog.entries(language: language);
    }
  }

  Future<void> _loadPersonal() async {
    final items = await widget.repository.getAllSupplements();
    if (mounted) setState(() => personal = items);
  }

  Future<void> _refresh() async {
    await catalog.refresh();
    if (mounted) {
      setState(() {
        entries = catalog.entries(language: language);
      });
    }
  }

  bool _isAdded(CatalogSubstance e) =>
      personal.any((s) => s.isInOverview && _matches(e, s));
  Iterable<Map<String, dynamic>> _sport(CatalogSubstance e) =>
      (e.substance['regulatory'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .where((r) {
            final now = DateTime.now();
            final from = DateTime.tryParse(
              r['effective_date']?.toString() ?? '',
            );
            final to = DateTime.tryParse(r['expires_at']?.toString() ?? '');
            final today = DateTime(now.year, now.month, now.day);
            return r['domain'] == 'sport' &&
                (from == null || !from.isAfter(today)) &&
                (to == null || !to.isBefore(today));
          });
  bool _visible(CatalogSubstance e) {
    final tags = [
      ...(e.substance['types'] as List? ?? []),
      ...(e.substance['classification_tags'] as List? ?? []),
    ];
    if (category != null &&
        (!tags.contains(category) ||
            tags.contains('hormone') ||
            tags.contains('peptide') ||
            supplementAdvice(e.substance) == SupplementAdvice.medical)) {
      return false;
    }
    if (added != null && _isAdded(e) != added) return false;
    final sport = _sport(e)
        .where((r) => authority == null || r['authority'] == authority)
        .toList();
    if (authority != null && sport.isEmpty && status != 'unknown') return false;
    if (status != null &&
        (status == 'unknown'
            ? sport.isNotEmpty && sport.every((r) => r['status'] != 'unknown')
            : !sport.any((r) => r['status'] == status))) {
      return false;
    }
    return '${e.name} ${e.description} ${(e.translation['aliases'] as List? ?? []).join(' ')} ${tags.join(' ')}'
        .toLowerCase()
        .contains(query);
  }

  Future<void> _filters(List<CatalogSubstance> all) async {
    final l = AppLocalizations.of(context)!;
    final categories = <String>{
      for (final e in all)
        ...[
          ...(e.substance['types'] as List? ?? []),
          ...(e.substance['classification_tags'] as List? ?? []),
        ].whereType<String>(),
    }.toList()..sort();
    final authorities = <String>{
      for (final e in all)
        for (final r in _sport(e))
          if (r['authority'] is String) r['authority'] as String,
    }.toList()..sort();
    const allValue = '__all__';
    final safeCategories = categories
        .where(
          (c) => !{
            'drug',
            'hormone',
            'peptide',
            'prescription_drug',
            'performance_enhancing_drug',
            'anabolic_agent',
          }.contains(c),
        )
        .toList();
    await showGlassBottomMenu<void>(
      context: context,
      title: l.suppFilters,
      contentBuilder: (ctx, close) => StatefulBuilder(
        builder: (ctx, update) {
          void change(VoidCallback action) {
            update(action);
            setState(() {});
          }

          Widget field(
            String label,
            String selected,
            List<PlatformAdaptivePopupMenuItem<String>> options,
            ValueChanged<String> onSelected,
          ) => Padding(
            padding: const EdgeInsets.only(bottom: DesignConstants.spacingS),
            child: PlatformAdaptiveMultiSelectField<String>(
              label: label,
              selected: [selected],
              items: options,
              onToggled: (value) => change(() => onSelected(value)),
            ),
          );
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              field(l.suppCategory, category ?? allValue, [
                PlatformAdaptivePopupMenuItem(
                  value: allValue,
                  label: l.suppAll,
                ),
                for (final c in safeCategories)
                  PlatformAdaptivePopupMenuItem(
                    value: c,
                    label: _displayLabel(ctx, c),
                  ),
              ], (value) => category = value == allValue ? null : value),
              field(
                l.suppMyFilter,
                added == null ? allValue : (added! ? 'added' : 'not_added'),
                [
                  PlatformAdaptivePopupMenuItem(
                    value: allValue,
                    label: l.suppAll,
                  ),
                  PlatformAdaptivePopupMenuItem(
                    value: 'added',
                    label: l.suppAdded,
                  ),
                  PlatformAdaptivePopupMenuItem(
                    value: 'not_added',
                    label: l.suppNotAdded,
                  ),
                ],
                (value) => added = value == allValue ? null : value == 'added',
              ),
              field(l.suppAuthority, authority ?? allValue, [
                PlatformAdaptivePopupMenuItem(
                  value: allValue,
                  label: l.suppAll,
                ),
                for (final a in authorities)
                  PlatformAdaptivePopupMenuItem(value: a, label: a),
              ], (value) => authority = value == allValue ? null : value),
              field(l.suppSportStatus, status ?? allValue, [
                PlatformAdaptivePopupMenuItem(
                  value: allValue,
                  label: l.suppAll,
                ),
                for (final value in [
                  'prohibited',
                  'permitted',
                  'restricted',
                  'conditional',
                  'not_listed',
                  'unknown',
                ])
                  PlatformAdaptivePopupMenuItem(
                    value: value,
                    label: value == 'unknown'
                        ? l.suppUnknown
                        : _displayLabel(ctx, value),
                  ),
              ], (value) => status = value == allValue ? null : value),
              const SizedBox(height: DesignConstants.spacingM),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => change(() {
                    category = 'dietary_supplement';
                    added = null;
                    authority = null;
                    status = null;
                  }),
                  child: Text(l.suppReset),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _open(
    CatalogSubstance item, {
    BuildContext? source,
    WidgetBuilder? sourceBuilder,
    MorphSourceVisibilityCallback? visibility,
  }) async {
    await Navigator.of(context).push(
      CardMorphRoute(
        sourceContext: source,
        sourceBuilder: sourceBuilder,
        onSourceVisibilityChanged: visibility,
        builder: (_) => SupplementCatalogDetailScreen(
          item: item,
          catalog: catalog,
          repository: widget.repository,
        ),
      ),
    );
    await _loadPersonal();
  }

  Future<void> _addFromList(CatalogSubstance item) async {
    final all = await widget.repository.getAllSupplements();
    if (!mounted) return;
    final existing = all.where((s) => _matches(item, s)).firstOrNull;
    final units =
        (item.substance['tracking'] as Map<String, dynamic>?)?['units']
            as List? ??
        [];
    final basis = item.trackingBasis;
    final recommendation = existing == null
        ? await _resolveRecommendation(context, item)
        : null;
    if (!mounted) return;
    await showSupplementEditor(
      context,
      repository: widget.repository,
      supplementToEdit: existing?.withOverview(true),
      initialSupplement: existing == null
          ? Supplement(
              code: item.code,
              name: item.name,
              defaultDose: recommendation?.amount ?? 0,
              dailyGoal: recommendation?.amount,
              schedule: recommendation?.schedule ?? const SupplementSchedule(),
              unit:
                  recommendation?.unit ??
                  (units.isEmpty
                      ? 'mg'
                      : normalizeSupplementUnit(units.first as String)),
            )
          : null,
      trackingBasisNote: [
        if (basis != null) '${basis['target']}: ${basis['note']}',
        recommendation?.conditions,
      ].whereType<String>().where((text) => text.isNotEmpty).join('\n\n'),
    );
    if (mounted) await _loadPersonal();
  }

  Future<void> _editStackItem(Supplement item) async {
    await showSupplementEditor(
      context,
      repository: widget.repository,
      supplementToEdit: item,
    );
    if (mounted) await _loadPersonal();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final top = MediaQuery.paddingOf(context).top + kToolbarHeight;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlobalAppBar(title: l.supplementTrackerTitle),
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: top),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocus,
                        decoration: InputDecoration(
                          labelText: l.suppSearch,
                          prefixIcon: const Icon(LucideIcons.search),
                          suffixIcon: _searchFocus.hasFocus || query.isNotEmpty
                              ? IconButton(
                                  tooltip: l.clearSearch,
                                  icon: const Icon(LucideIcons.x),
                                  onPressed: () {
                                    _searchController.clear();
                                    _searchFocus.unfocus();
                                    setState(() => query = '');
                                  },
                                )
                              : null,
                        ),
                        onChanged: (value) =>
                            setState(() => query = value.toLowerCase().trim()),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FutureBuilder<List<CatalogSubstance>>(
                      future: entries,
                      builder: (context, snap) {
                        final count =
                            (category != 'dietary_supplement' ? 1 : 0) +
                            (authority != null ? 1 : 0) +
                            (status != null ? 1 : 0) +
                            (added != null ? 1 : 0);
                        final theme = Theme.of(context);
                        final active = count > 0;
                        return Tooltip(
                          message: l.suppFilters,
                          child: Semantics(
                            button: true,
                            label: l.suppFilters,
                            child: GestureDetector(
                              onTap: snap.hasData
                                  ? () => _filters(snap.data!)
                                  : null,
                              behavior: HitTestBehavior.opaque,
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: active
                                      ? theme.colorScheme.primary
                                      : (theme.inputDecorationTheme.fillColor ??
                                            (theme.brightness == Brightness.dark
                                                ? const Color(0xFF2C2C2E)
                                                : const Color(0xFFF3F3F3))),
                                  borderRadius: BorderRadius.circular(
                                    DesignConstants.borderRadiusM,
                                  ),
                                ),
                                child: Center(
                                  child: active
                                      ? Text(
                                          '$count',
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                                color:
                                                    theme.colorScheme.onPrimary,
                                                fontWeight: FontWeight.bold,
                                              ),
                                        )
                                      : Icon(
                                          LucideIcons.list_filter,
                                          color: theme
                                              .colorScheme
                                              .onSurfaceVariant,
                                          size: 22,
                                        ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FutureBuilder<List<CatalogSubstance>>(
                  future: entries,
                  builder: (context, snap) {
                    if (snap.hasError && personal.isEmpty) {
                      return Center(child: Text(l.suppCatalogError));
                    }
                    if (!snap.hasData && personal.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final catalogItems = snap.data ?? <CatalogSubstance>[];
                    final matches = catalogItems
                        .where((e) => _visible(e) && !_isAdded(e))
                        .toList();
                    final removedCustom = personal
                        .where(
                          (item) =>
                              !item.isInOverview &&
                              !catalogItems.any(
                                (entry) => _matches(entry, item),
                              ) &&
                              item.name.toLowerCase().contains(query),
                        )
                        .toList();
                    final stack =
                        personal
                            .where(
                              (item) =>
                                  item.isInOverview &&
                                  (added != false) &&
                                  (item.name.toLowerCase().contains(query) ||
                                      localizeSupplementName(
                                        item,
                                        l,
                                      ).toLowerCase().contains(query)),
                            )
                            .toList()
                          ..sort(
                            (a, b) => a.name.toLowerCase().compareTo(
                              b.name.toLowerCase(),
                            ),
                          );
                    final hasCatalogResults =
                        added != true &&
                        (matches.isNotEmpty || removedCustom.isNotEmpty);
                    if (stack.isEmpty && !hasCatalogResults) {
                      if (!snap.hasData && !snap.hasError) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return Center(
                        child: Text(
                          snap.hasError ? l.suppCatalogError : l.suppNoResults,
                        ),
                      );
                    }
                    return AppScrollbar(
                      builder: (context, scrollController) => ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                        children: [
                          if (stack.isNotEmpty) ...[
                            AppSectionHeader(title: l.suppStack),
                            for (final item in stack)
                              GlassActionableCard(
                                dismissibleKey: Key('supp_${item.id}'),
                                onDelete: () async {
                                  await widget.repository.updateSupplement(
                                    item.withOverview(false),
                                  );
                                  await _loadPersonal();
                                },
                                confirmDelete: () => showDeleteConfirmation(
                                  context,
                                  title: l.suppRemove,
                                  content: l.suppRemoveConfirm,
                                  confirmLabel: l.suppRemove,
                                ),
                                deleteLabel: l.suppRemove,
                                child: SummaryCard(
                                  padding: EdgeInsets.zero,
                                  child: ListTile(
                                    minTileHeight: 64,
                                    minVerticalPadding:
                                        DesignConstants.spacingS,
                                    contentPadding:
                                        const EdgeInsetsDirectional.only(
                                          start: DesignConstants
                                              .cardPaddingInternal,
                                          end: DesignConstants.spacingS,
                                        ),
                                    title: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(localizeSupplementName(item, l)),
                                        Text(
                                          [
                                            if (item.dailyGoal != null)
                                              '${item.dailyGoal} ${item.unit}',
                                            if (!item.isTracked ||
                                                item.schedule.kind ==
                                                    'as_needed')
                                              l.suppScheduleAsNeeded
                                            else if (item.schedule.kind ==
                                                'daily')
                                              l.suppScheduleDaily
                                            else if (item.schedule.kind ==
                                                'weekdays')
                                              [
                                                for (var i = 0; i < 7; i++)
                                                  if ((item.schedule.weekdays &
                                                          (1 << i)) !=
                                                      0)
                                                    DateFormat.E(
                                                      Localizations.localeOf(
                                                        context,
                                                      ).toString(),
                                                    ).format(
                                                      DateTime(2024, 1, i + 1),
                                                    ),
                                              ].join(', '),
                                          ].join(' · '),
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                      ],
                                    ),
                                    trailing: IconButton(
                                      icon: const Icon(LucideIcons.pencil),
                                      tooltip: l.edit,
                                      onPressed: () => _editStackItem(item),
                                    ),
                                    onTap: () async {
                                      final match = catalogItems
                                          .where((e) => _matches(e, item))
                                          .firstOrNull;
                                      if (match != null) {
                                        await _open(match);
                                      } else {
                                        await _editStackItem(item);
                                      }
                                    },
                                  ),
                                ),
                              ),
                          ],
                          if (hasCatalogResults ||
                              (snap.hasError && added != true)) ...[
                            if (stack.isNotEmpty)
                              const SizedBox(height: DesignConstants.spacingM),
                            AppSectionHeader(title: l.suppAllCatalog),
                            if (snap.hasError)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                child: Text(
                                  snap.hasError
                                      ? l.suppCatalogError
                                      : l.suppNoResults,
                                ),
                              ),
                            for (final item in removedCustom)
                              SummaryCard(
                                padding: EdgeInsets.zero,
                                child: ListTile(
                                  minTileHeight: 64,
                                  minVerticalPadding: DesignConstants.spacingS,
                                  title: Text(localizeSupplementName(item, l)),
                                  trailing: IconButton(
                                    icon: const Icon(LucideIcons.plus),
                                    tooltip: l.suppAddStack,
                                    onPressed: () async {
                                      await widget.repository.updateSupplement(
                                        item.withOverview(true),
                                      );
                                      await _loadPersonal();
                                    },
                                  ),
                                ),
                              ),
                            for (final item in matches)
                              SummaryCard(
                                padding: EdgeInsets.zero,
                                child: ListTile(
                                  minTileHeight: 64,
                                  minVerticalPadding: DesignConstants.spacingS,
                                  contentPadding:
                                      const EdgeInsetsDirectional.only(
                                        start:
                                            DesignConstants.cardPaddingInternal,
                                        end: DesignConstants.spacingS,
                                      ),
                                  title: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        item.description,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(LucideIcons.plus),
                                    tooltip: l.suppAddStack,
                                    onPressed: () => _addFromList(item),
                                  ),
                                  onTap: () => _open(item),
                                ),
                              ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Container(
                height: DesignConstants.bottomVignetteHeight,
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
        opacity: _fabHidden ? 0 : 1,
        child: IgnorePointer(
          ignoring: _fabHidden,
          child: Builder(
            builder: (ctx) => GlassFab(
              label: l.suppCreateCustom,
              onPressed: () async {
                await Navigator.of(context).push(
                  CardMorphRoute(
                    sourceContext: ctx,
                    sourceBorderRadius: 28,
                    onSourceVisibilityChanged: (hidden) {
                      if (mounted) setState(() => _fabHidden = hidden);
                    },
                    builder: (_) =>
                        CreateSupplementScreen(repository: widget.repository),
                  ),
                );
                await _loadPersonal();
              },
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

class SupplementCatalogDetailScreen extends StatefulWidget {
  const SupplementCatalogDetailScreen({
    super.key,
    required this.item,
    required this.catalog,
    required this.repository,
  });
  final CatalogSubstance item;
  final SupplementCatalog catalog;
  final SupplementRepository repository;
  @override
  State<SupplementCatalogDetailScreen> createState() => _DetailState();
}

class _DetailState extends State<SupplementCatalogDetailScreen> {
  Supplement? personal;
  Supplement? removedPersonal;
  List<CatalogSubstance> related = [];
  Map<String, CatalogSource> sources = {};
  bool saving = false;
  bool personalLoaded = false;
  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final all = await widget.repository.getAllSupplements();
      if (!mounted) return;
      setState(() {
        personal = all
            .where((s) => s.isInOverview && _matches(widget.item, s))
            .firstOrNull;
        removedPersonal = all
            .where((s) => !s.isInOverview && _matches(widget.item, s))
            .firstOrNull;
        personalLoaded = true;
      });
      final sourceMap = await widget.catalog.sources();
      final items = await widget.catalog.entries(
        language: widget.item.translation['language'] as String? ?? 'en',
      );
      final relatedIds = <String>{
        if (widget.item.substance['parent_id'] is String)
          widget.item.substance['parent_id'] as String,
        ...(widget.item.substance['related_ids'] as List? ?? [])
            .whereType<String>(),
      };
      final links = items
          .where(
            (e) =>
                relatedIds.contains(e.id) ||
                e.substance['parent_id'] == widget.item.id,
          )
          .toList();
      if (!mounted) return;
      setState(() {
        related = links;
        sources = sourceMap;
      });
    } catch (e) {
      debugPrint('Supplement details could not load: $e');
    }
  }

  Future<void> _add() async {
    if (saving || personal != null) return;
    setState(() => saving = true);
    try {
      final all = await widget.repository.getAllSupplements();
      if (!mounted) return;
      final existing = all.where((s) => _matches(widget.item, s)).firstOrNull;
      if (existing != null) {
        if (!existing.isInOverview) {
          await widget.repository.updateSupplement(existing.withOverview(true));
        }
        await _load();
        return;
      }
      final tracking =
          widget.item.substance['tracking'] as Map<String, dynamic>?;
      final units = tracking?['units'] as List? ?? [];
      final basisNote = _basisNote();
      final recommendation = await _resolveRecommendation(context, widget.item);
      if (!mounted) return;
      final initial = Supplement(
        code: widget.item.code,
        name: widget.item.name,
        defaultDose: recommendation?.amount ?? 0,
        unit:
            recommendation?.unit ??
            (units.isEmpty
                ? 'mg'
                : normalizeSupplementUnit(units.first as String)),
        dailyGoal: recommendation?.amount,
        schedule: recommendation?.schedule ?? const SupplementSchedule(),
      );
      await showSupplementEditor(
        context,
        initialSupplement: initial,
        trackingBasisNote: [
          basisNote,
          recommendation?.conditions,
        ].whereType<String>().where((text) => text.isNotEmpty).join('\n\n'),
        repository: widget.repository,
      );
      await _load();
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> _remove() async {
    final current = personal;
    if (current == null || saving) return;
    setState(() => saving = true);
    try {
      await widget.repository.updateSupplement(current.withOverview(false));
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
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  String? _basisNote() {
    final basis = widget.item.trackingBasis;
    return basis == null ? null : '${basis['target']}: ${basis['note']}';
  }

  Future<void> _edit() async {
    final current = personal;
    if (current == null) return;
    await showSupplementEditor(
      context,
      supplementToEdit: current,
      trackingBasisNote: _basisNote(),
      repository: widget.repository,
    );
    await _load();
  }

  Future<void> _linkExisting() async {
    if (saving) return;
    final l = AppLocalizations.of(context)!;
    setState(() => saving = true);
    try {
      final all = await widget.repository.getAllSupplements();
      if (!mounted) return;
      if (all.any((s) => _matches(widget.item, s))) {
        await _load();
        return;
      }
      final candidates = all
          .where(
            (s) =>
                (s.code == null || s.code!.isEmpty) &&
                (widget.item.id != 'caffeine' || s.unit == 'mg'),
          )
          .toList();
      if (candidates.isEmpty) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.suppNoCandidates)));
        return;
      }
      final basis = widget.item.trackingBasis;
      final selected = await showGlassBottomMenu<Supplement>(
        context: context,
        title: l.suppLinkExisting,
        actions: [
          for (final item in candidates)
            GlassMenuAction(
              icon: LucideIcons.link,
              label: item.name,
              subtitle: (() {
                final doseNumber =
                    item.defaultDose == item.defaultDose.roundToDouble()
                    ? item.defaultDose.toInt().toString()
                    : item.defaultDose.toString();
                final doseText = item.defaultDose > 0
                    ? '$doseNumber ${item.unit}'
                    : item.unit;
                return basis == null
                    ? doseText
                    : '$doseText • ${basis['target']}';
              })(),
              onTap: () {},
              result: item,
            ),
        ],
      );
      if (selected == null || !mounted) return;
      if (basis != null) {
        final accepted = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l.suppBasisConfirmTitle),
            content: Text(
              '${l.suppBasisConfirmHelp}\n\n${basis['target']}: ${basis['note']}',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(l.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(l.confirm),
              ),
            ],
          ),
        );
        if (accepted != true || !mounted) return;
      }
      await widget.repository.updateSupplement(
        Supplement(
          id: selected.id,
          code: widget.item.code,
          name: selected.name,
          defaultDose: selected.defaultDose,
          unit: selected.unit,
          dailyGoal: selected.dailyGoal,
          dailyLimit: selected.dailyLimit,
          notes: selected.notes,
          isBuiltin: selected.isBuiltin,
          isTracked: selected.isTracked,
          isInOverview: true,
          schedule: selected.schedule,
        ),
      );
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.suppLinked)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.suppLinkError)));
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> _source(String id, int number) async {
    final l = AppLocalizations.of(context)!;
    final source = sources[id];
    if (source == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.suppSourceUnavailable)));
      return;
    }
    final r = source.record;
    await showGlassBottomMenu<void>(
      context: context,
      title: '[${number + 1}] ${l.suppSourceList}',
      contentBuilder: (ctx, close) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(ctx).height * 0.6,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(source.title, style: Theme.of(ctx).textTheme.titleMedium),
              if (r['authors'] is List && (r['authors'] as List).isNotEmpty)
                Text((r['authors'] as List).join(', ')),
              Text(
                [r['journal'], r['year'], r['publication_status']]
                    .where((x) => x != null && x.toString().isNotEmpty)
                    .join(' · '),
              ),
              if (r['doi'] != null) Text('DOI: ${r['doi']}'),
              if (r['pmid'] != null) Text('PMID: ${r['pmid']}'),
              if (r['access_status'] != null)
                Text('Access: ${_label(r['access_status'].toString())}'),
              if (r['related_source_ids'] is List &&
                  (r['related_source_ids'] as List).isNotEmpty) ...[
                const SizedBox(height: 8),
                for (final relatedId in r['related_source_ids'] as List)
                  if (sources[relatedId] case final other?)
                    TextButton(
                      onPressed: () async {
                        final uri = Uri.tryParse(other.url);
                        if (uri != null && uri.scheme == 'https') {
                          await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );
                        }
                      },
                      child: Text(
                        '${_label(other.record['publication_status']?.toString() ?? '')}: ${other.title}',
                      ),
                    ),
              ],
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () async {
                  final uri = Uri.tryParse(source.url);
                  if (uri != null && uri.scheme == 'https') {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
                icon: const Icon(LucideIcons.external_link),
                label: Text(l.suppOpenSource),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<InlineSpan> _cited(String text, List<String> citations) {
    final spans = <InlineSpan>[];
    var pos = 0;
    for (final match in RegExp(r'\{ref:([^}]+)\}').allMatches(text)) {
      spans.add(TextSpan(text: text.substring(pos, match.start)));
      final id = match.group(1)!;
      final index = citations.indexOf(id);
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: InkWell(
            onTap: () => _source(id, index),
            child: Text(
              '[${index + 1}]',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      );
      pos = match.end;
    }
    spans.add(TextSpan(text: text.substring(pos)));
    return spans;
  }

  Widget _section(
    Map<String, dynamic> section,
    List<String> citations, {
    bool initial = false,
  }) {
    final l = AppLocalizations.of(context)!;
    final metadata = <String>[
      if (section['evidence_certainty'] != null)
        '${l.suppEvidenceCertainty}: ${_displayLabel(context, section['evidence_certainty'].toString())}',
      if (section['population'] != null)
        '${l.suppPopulation}: ${section['population']}',
      if (section['last_reviewed'] != null)
        '${l.suppLastReviewed}: ${section['last_reviewed']}',
    ];
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            style: Theme.of(context).textTheme.bodyMedium,
            children: _cited(section['text']?.toString() ?? '', citations),
          ),
        ),
        if (metadata.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            metadata.join('\n'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
    if (initial) {
      return Padding(
        padding: const EdgeInsets.all(DesignConstants.cardPaddingInternal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              section['heading']?.toString() ?? l.suppOther,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            content,
          ],
        ),
      );
    }
    return ExpansionTile(
      title: Text(
        section['heading']?.toString() ?? l.suppOther,
        style:
            ListTileTheme.of(context).titleTextStyle ??
            Theme.of(context).textTheme.titleMedium,
      ),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [content],
    );
  }

  Widget _group(
    String title,
    List<Map<String, dynamic>> sections,
    List<String> citations, {
    bool openFirst = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AppSectionHeader(title: title),
      SummaryCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (var i = 0; i < sections.length; i++)
              _section(sections[i], citations, initial: openFirst && i == 0),
          ],
        ),
      ),
      const SizedBox(height: 12),
    ],
  );
  List<Map<String, dynamic>> _lawProhibitions(
    List<Map<String, dynamic>> regulatory,
  ) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return regulatory.where((r) {
      if (r['domain'] != 'law' || r['status'] != 'prohibited') return false;
      final from = DateTime.tryParse(r['effective_date']?.toString() ?? '');
      final to = DateTime.tryParse(r['expires_at']?.toString() ?? '');
      return (from == null || !from.isAfter(today)) &&
          (to == null || !to.isBefore(today));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final sections = (widget.item.translation['sections'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final regulatory = (widget.item.substance['regulatory'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final lawProhibitions = _lawProhibitions(regulatory);
    final hasHighSafetyNotice =
        supplementAdvice(widget.item.substance) != SupplementAdvice.none ||
        lawProhibitions.isNotEmpty;
    final types = [
      ...(widget.item.substance['types'] as List? ?? []),
      ...(widget.item.substance['classification_tags'] as List? ?? []),
    ].whereType<String>().map((tag) => _displayLabel(context, tag)).toList();
    final refs = <String>[];
    void addRef(String? id) {
      if (id != null && !refs.contains(id)) refs.add(id);
    }

    for (final section in sections) {
      for (final m in RegExp(
        r'\{ref:([^}]+)\}',
      ).allMatches(section['text']?.toString() ?? '')) {
        addRef(m.group(1));
      }
    }
    for (final r in regulatory) {
      for (final id in (r['source_ids'] as List? ?? []).whereType<String>()) {
        addRef(id);
      }
    }
    final groups = <(String, Set<String>)>[
      (l.suppAbout, {'overview', 'mechanism'}),
      (l.suppEffects, {'effects', 'evidence_summary'}),
      (l.suppMedicalUse, {'medical_use'}),
      (l.suppAmounts, {'studied_amounts'}),
      (l.suppSafety, {'risks', 'interactions'}),
      (l.suppLegal, {'regulatory_status'}),
    ];
    final known = {...groups.expand((g) => g.$2), 'limitations'};
    final top = MediaQuery.paddingOf(context).top + kToolbarHeight;
    final isAi =
        widget.item.sourceStatus == 'ai_generated_source' ||
        widget.item.translation['translation_status'] == 'ai_generated_source';
    final colors = Theme.of(context).colorScheme;
    return ExpansionTileTheme(
      data: ExpansionTileThemeData(
        textColor: colors.onSurface,
        collapsedTextColor: colors.onSurface,
        iconColor: colors.onSurfaceVariant,
        collapsedIconColor: colors.onSurfaceVariant,
      ),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: GlobalAppBar(
          title: widget.item.name,
          actions: [
            if (personal != null)
              IconButton(
                tooltip: l.suppRemove,
                onPressed: saving ? null : _remove,
                icon: const Icon(LucideIcons.trash),
              ),
          ],
        ),
        body: Stack(
          children: [
            ListView(
              padding: EdgeInsets.fromLTRB(16, top + 8, 16, 112),
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (types.isNotEmpty) ...[
                      Wrap(
                        spacing: DesignConstants.spacingS,
                        runSpacing: DesignConstants.spacingS,
                        children: [
                          for (final type in types) _DetailBadge(label: type),
                        ],
                      ),
                      const SizedBox(height: DesignConstants.spacingM),
                    ],
                    Text(
                      widget.item.description,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (widget.item.trackingBasis case final basis?) ...[
                      const SizedBox(height: DesignConstants.spacingM),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(DesignConstants.spacingM),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHighest.withValues(
                            alpha: 0.45,
                          ),
                          borderRadius: BorderRadius.circular(
                            DesignConstants.borderRadiusM,
                          ),
                          border: Border.all(
                            color: colors.outlineVariant.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Text(
                          '${basis['target']}: ${basis['note']}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                    if (supplementAdvice(widget.item.substance) !=
                        SupplementAdvice.none) ...[
                      const SizedBox(height: DesignConstants.spacingM),
                      Text(
                        supplementAdvice(widget.item.substance) ==
                                SupplementAdvice.medical
                            ? l.suppMedicalAdvice
                            : l.suppAdviceUnknown,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: colors.error),
                      ),
                    ],
                    if (lawProhibitions.isNotEmpty) ...[
                      const SizedBox(height: DesignConstants.spacingM),
                      Container(
                        key: const ValueKey('law_prohibition_notice'),
                        width: double.infinity,
                        padding: const EdgeInsets.all(DesignConstants.spacingM),
                        decoration: BoxDecoration(
                          color: colors.errorContainer.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(
                            DesignConstants.borderRadiusM,
                          ),
                          border: Border.all(
                            color: colors.error.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Text(
                          lawProhibitions
                              .map(
                                (r) =>
                                    '${r['jurisdiction'] ?? l.suppUnknown}: ${_displayLabel(context, 'prohibited')} (${r['authority'] ?? l.suppUnknown})',
                              )
                              .join('\n'),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.onErrorContainer),
                        ),
                      ),
                    ],
                  ],
                ),
                if (personal case final s?) ...[
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: _edit,
                    borderRadius: BorderRadius.circular(
                      DesignConstants.borderRadiusL,
                    ),
                    child: Padding(
                      padding: EdgeInsets.zero,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppSectionHeader(
                            title: l.suppMySupplement,
                            action: Icon(
                              LucideIcons.chevron_right,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                          if (s.dailyGoal != null)
                            _ValueRow(
                              l.dailyGoalLabel,
                              '${s.dailyGoal} ${s.unit}',
                            ),
                          if (s.dailyLimit != null)
                            _ValueRow(
                              l.dailyLimitLabel,
                              '${s.dailyLimit} ${s.unit}',
                            ),
                          if (s.defaultDose > 0 && s.defaultDose != s.dailyGoal)
                            _ValueRow(
                              l.defaultDoseLabel,
                              '${s.defaultDose} ${s.unit}',
                            ),
                          _ValueRow(
                            l.currentlyTracking,
                            s.isTracked ? l.suppOn : l.suppOff,
                          ),
                          if (s.notes?.isNotEmpty ?? false)
                            _ValueRow(l.notesLabel, s.notes!),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ] else if (personalLoaded) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: saving ? null : _linkExisting,
                      icon: const Icon(LucideIcons.link),
                      label: Text(l.suppLinkExisting),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                for (final group in groups) ...[
                  if (sections.any((s) => group.$2.contains(s['kind'])))
                    _group(
                      group.$1,
                      sections
                          .where((s) => group.$2.contains(s['kind']))
                          .toList(),
                      refs,
                      openFirst:
                          group.$1 == l.suppAbout ||
                          (group.$1 == l.suppSafety && hasHighSafetyNotice),
                    ),
                  if (group.$1 == l.suppLegal && regulatory.isNotEmpty) ...[
                    if (!sections.any((s) => s['kind'] == 'regulatory_status'))
                      AppSectionHeader(title: l.suppLegal),
                    SummaryCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (final r in regulatory) ...[
                            if (r != regulatory.first)
                              Divider(
                                height: 1,
                                indent: 16,
                                endIndent: 16,
                                color: Theme.of(context)
                                    .colorScheme
                                    .outlineVariant
                                    .withValues(alpha: 0.35),
                              ),
                            ExpansionTile(
                              title: Text(
                                r['authority']?.toString() ?? l.suppUnknown,
                                style:
                                    ListTileTheme.of(context).titleTextStyle ??
                                    Theme.of(context).textTheme.titleMedium,
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    _StatusBadge(
                                      key: ValueKey(
                                        'regulatory_status_${r['id']}',
                                      ),
                                      record: r,
                                    ),
                                    Text(
                                      '${_timeStatus(r, l)} · ${r['jurisdiction'] ?? l.suppUnknown}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              childrenPadding: const EdgeInsets.fromLTRB(
                                16,
                                0,
                                16,
                                16,
                              ),
                              children: [
                                if (r['status'] == 'not_listed')
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Text(l.suppNotListedNote),
                                    ),
                                  ),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text.rich(
                                    TextSpan(
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                      children: _cited(
                                        '${_displayLabel(context, r['domain']?.toString() ?? 'unknown')}\n${l.suppEffective}: ${r['effective_date'] ?? l.suppUnknown}${r['expires_at'] == null ? '' : ' – ${r['expires_at']}'}\n${l.suppLastChecked}: ${r['last_checked'] ?? l.suppUnknown}\n${r['conditions'] ?? ''}${(r['source_ids'] as List? ?? []).whereType<String>().where(refs.contains).map((id) => ' {ref:$id}').join()}',
                                        refs,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
                if (sections.any((s) => !known.contains(s['kind'])))
                  _group(
                    l.suppOther,
                    sections.where((s) => !known.contains(s['kind'])).toList(),
                    refs,
                  ),
                if (related.isNotEmpty) ...[
                  AppSectionHeader(title: l.suppRelated),
                  SummaryCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final item in related)
                          ListTile(
                            title: Text(item.name),
                            trailing: const Icon(LucideIcons.chevron_right),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => SupplementCatalogDetailScreen(
                                  item: item,
                                  catalog: widget.catalog,
                                  repository: widget.repository,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                AppSectionHeader(title: l.suppEvidence),
                SummaryCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final section in sections.where(
                        (s) => s['kind'] == 'limitations',
                      ))
                        _section(section, refs),
                      ExpansionTile(
                        title: Text(
                          l.suppAllSources,
                          style:
                              ListTileTheme.of(context).titleTextStyle ??
                              Theme.of(context).textTheme.titleMedium,
                        ),
                        children: [
                          for (var i = 0; i < refs.length; i++)
                            ListTile(
                              title: Text(
                                '[${i + 1}] ${sources[refs[i]]?.title ?? refs[i]}',
                              ),
                              onTap: () => _source(refs[i], i),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                AppSectionHeader(title: l.suppInformation),
                Padding(
                  padding: const EdgeInsets.only(left: 4, top: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isAi)
                        Text(l.suppReviewAi)
                      else
                        Text(
                          '${l.suppLastReviewed}: ${widget.item.translation['reviewed_at'] ?? l.suppUnknown}',
                        ),
                      Text(
                        '${l.suppContentLanguage}: ${widget.item.translation['language'] ?? 'en'}',
                      ),
                      Text(l.suppNoMedicalAdvice),
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          alignment: Alignment.centerLeft,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => launchUrl(
                          Uri.parse(
                            'https://github.com/rfivesix/OpenSupplementDB',
                          ),
                          mode: LaunchMode.externalApplication,
                        ),
                        child: const Text('OpenSupplementDB · CC BY 4.0'),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          alignment: Alignment.centerLeft,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => launchUrl(
                          Uri.parse(
                            'https://creativecommons.org/licenses/by/4.0/',
                          ),
                          mode: LaunchMode.externalApplication,
                        ),
                        child: const Text('CC BY 4.0'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Container(
                  height: DesignConstants.bottomVignetteHeight,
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
        floatingActionButton: personalLoaded && personal == null && !saving
            ? GlassFab(
                label: removedPersonal == null ? l.suppAddMine : l.suppRestore,
                onPressed: _add,
              )
            : null,
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow(this.label, this.value);
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

/// The same outlined classification treatment used in exercise details.
class _DetailBadge extends StatelessWidget {
  const _DetailBadge({required this.label, this.color});
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = color ?? scheme.onSurface;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignConstants.spacingM,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: foreground.withValues(alpha: color == null ? 0.08 : 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color:
              color?.withValues(alpha: 0.55) ??
              scheme.outlineVariant.withValues(alpha: 0.8),
        ),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({super.key, required this.record});
  final Map<String, dynamic> record;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final status = record['status']?.toString() ?? 'unknown';
    final current = _timeStatus(record, l) == l.suppCurrent;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final Color? color = !current
        ? null
        : switch (status) {
            'prohibited' => Theme.of(context).colorScheme.error,
            'restricted' || 'conditional' =>
              dark ? const Color(0xFFFFC46B) : const Color(0xFF8A4B00),
            'permitted' || 'not_listed' =>
              dark ? const Color(0xFF81C995) : const Color(0xFF216E39),
            _ => null,
          };
    return _DetailBadge(label: _displayLabel(context, status), color: color);
  }
}
