import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../generated/app_localizations.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/global_app_bar.dart';
import '../app/presentation/widgets/glass_bottom_menu.dart';
import '../exercise_catalog/presentation/exercise_mapping_screen.dart';
import 'share_link_codec.dart';
import 'share_link_repository.dart';

/// Entry point for an incoming web or app link. Import only happens after the
/// user has inspected the content and explicitly confirmed it.
class ShareLinkPreviewScreen extends StatefulWidget {
  const ShareLinkPreviewScreen({super.key, this.payload, this.error});

  final ShareLinkPayload? payload;
  final String? error;

  @override
  State<ShareLinkPreviewScreen> createState() => _ShareLinkPreviewScreenState();
}

class _ShareLinkPreviewScreenState extends State<ShareLinkPreviewScreen> {
  bool _started = false;
  bool _busy = false;
  bool _importFailed = false;

  void _leavePreview() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed('/');
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started || widget.payload == null) return;
    _started = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _showPreview());
  }

  Future<void> _showPreview() async {
    if (!mounted) return;
    final payload = widget.payload!;
    final accepted = await showGlassBottomMenu<bool>(
      context: context,
      title: AppLocalizations.of(context)!.shareImportPreview,
      contentBuilder: (sheetContext, close) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              payload.name,
              style: Theme.of(sheetContext).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(_summary(payload)),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: ListView(
                children: _previewLines(payload)
                    .map(
                      (line) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Text(line),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 16),
            AppButton.primary(
              label: AppLocalizations.of(context)!.shareImportConfirm,
              onPressed: () => Navigator.of(sheetContext).pop(true),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (accepted != true) {
      _leavePreview();
      return;
    }
    setState(() {
      _busy = true;
      _importFailed = false;
    });
    try {
      await ShareLinkRepository(
        reviewExercises: reviewWorkoutExercises(context),
      ).import(payload);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.shareImportSuccess),
        ),
      );
      _leavePreview();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _importFailed = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.shareImportInvalid),
        ),
      );
    }
  }

  String _summary(ShareLinkPayload payload) {
    final l10n = AppLocalizations.of(context)!;
    if (payload.type == 'routine') {
      final count = (payload.data['exercises'] as List).length;
      return '${l10n.routineShareTitle} · $count ${l10n.shareExercisesLabel}';
    }
    if (payload.type == 'plan') {
      final days = payload.data['days'] as List;
      final workouts = days.where((day) => day != null).length;
      final planLabel = payload.data['kind'] == 'week'
          ? l10n.sharePlanWeekly
          : l10n.sharePlanSequence;
      return '$planLabel · ${days.length} ${l10n.shareDays} · '
          '$workouts ${l10n.workoutsLabel}';
    }
    if (payload.type == 'workout') {
      final date = DateTime.parse(payload.data['start'] as String);
      final formatted = DateFormat.yMMMd(
        Localizations.localeOf(context).toString(),
      ).format(date);
      final count = (payload.data['sets'] as List).length;
      return '${l10n.workoutShareTitle} · $formatted · '
          '$count ${l10n.shareSetsLabel}';
    }
    final items = payload.data['items'] as List;
    double total(String key) => items.fold<double>(0, (sum, raw) {
      final item = raw as Map;
      return sum +
          ((item[key] as num?)?.toDouble() ?? 0) *
              ((item['grams'] as num).toDouble()) /
              100;
    });
    final portions = payload.data['portions'] as int? ?? 1;
    final macros =
        '${total('kcal').round()} kcal · '
        '${total('protein').round()} g ${l10n.protein} · '
        '${total('carbs').round()} g ${l10n.carbs} · '
        '${total('fat').round()} g ${l10n.fat}';
    return '${l10n.mealTypeLabel} · '
        '${l10n.mealServingsSummary(portions.toString())} · '
        '$macros';
  }

  List<String> _previewLines(ShareLinkPayload payload) {
    if (payload.type == 'routine') {
      return (payload.data['exercises'] as List).map((raw) {
        final row = Map<String, dynamic>.from(raw as Map);
        final count = (row['sets'] as List).length;
        final targets = (row['sets'] as List)
            .map((raw) {
              final set = raw as Map;
              final reps = set['reps'];
              final weight = set['weight'];
              if (reps == null && weight == null) return '–';
              return '${reps ?? '–'}${weight == null ? '' : ' × $weight kg'}';
            })
            .join(', ');
        return '${row['name']} · $count '
            '${AppLocalizations.of(context)!.shareSetsLabel} · $targets';
      }).toList();
    }
    if (payload.type == 'plan') {
      return (payload.data['days'] as List).asMap().entries.map((entry) {
        final raw = entry.value;
        final name = raw == null
            ? AppLocalizations.of(context)!.shareRestDay
            : (raw as Map)['n'] as String;
        return '${entry.key + 1}. $name';
      }).toList();
    }
    if (payload.type == 'workout') {
      return (payload.data['sets'] as List).map((raw) {
        final set = raw as Map;
        final rpe =
            set['rpe'] as num? ??
            (set['rir'] is num ? 10 - (set['rir'] as num) : null);
        return '${set['exercise_name']} · ${set['weight_kg'] ?? '–'} kg × ${set['reps'] ?? '–'} · RPE ${rpe ?? '–'}';
      }).toList();
    }
    return (payload.data['items'] as List).map((raw) {
      final item = raw as Map;
      return '${item['name']} · ${item['grams']} ${item['unit'] ?? 'g'}';
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GlobalAppBar(title: AppLocalizations.of(context)!.share),
      body: Center(
        child: widget.error != null
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(AppLocalizations.of(context)!.shareImportInvalid),
                    const SizedBox(height: 16),
                    AppButton.secondary(
                      label: AppLocalizations.of(context)!.appTitle,
                      onPressed: _leavePreview,
                    ),
                  ],
                ),
              )
            : _busy
            ? const CircularProgressIndicator()
            : _importFailed
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: AppButton.primary(
                  label: AppLocalizations.of(context)!.shareImportRetry,
                  onPressed: _showPreview,
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}
