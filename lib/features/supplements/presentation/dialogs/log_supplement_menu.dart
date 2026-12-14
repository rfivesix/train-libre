// lib/features/supplements/presentation/dialogs/log_supplement_menu.dart
import 'package:material_ui/material_ui.dart';

import '../../../../util/design_constants.dart';

import '../../domain/repositories/supplement_repository.dart';
import '../../data/supplement_repository_impl.dart';
import '../../data/sources/supplement_local_data_source.dart';
import 'log_supplement_dialog_content.dart';
import '../../../../generated/app_localizations.dart';
import '../../domain/models/supplement.dart';
import '../../../../util/supplement_l10n.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../widgets/common/app_button.dart';

/// A menu that shows a list of supplements to choose from.
/// A selection menu for choosing a supplement to log.
///
/// Displays a list of all available supplements from the repository.
class LogSupplementMenu extends StatefulWidget {
  final SupplementRepository? repository;
  final VoidCallback close;

  const LogSupplementMenu({super.key, required this.close, this.repository});

  @override
  State<LogSupplementMenu> createState() => _LogSupplementMenuState();
}

class _LogSupplementMenuState extends State<LogSupplementMenu> {
  late final SupplementRepository _repo;
  List<Supplement> _supplements = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _repo =
        widget.repository ??
        SupplementRepositoryImpl(
          localDataSource: SupplementLocalDataSource.instance,
        );
    _loadSupplements();
  }

  Future<void> _loadSupplements() async {
    try {
      final supplements = await _repo.getAllSupplements();
      if (mounted) {
        setState(() {
          _supplements = supplements.where((s) => s.isInOverview).toList();
        });
      }
    } catch (e) {
      debugPrint('Error loading supplements: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_supplements.isEmpty) {
      return Center(child: Text(l10n.emptySupplements));
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ..._supplements.map(
          (s) => Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 6,
              horizontal: DesignConstants.spacingXS,
            ),
            child: Material(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white.withValues(alpha: 0.06)
                  : Colors.black.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.of(context).pop(s),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: DesignConstants.spacingM,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          localizeSupplementName(s, l10n),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      const Icon(LucideIcons.chevron_right, size: 22),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: DesignConstants.spacingM),
        Row(
          children: [
            Expanded(
              child: AppButton.secondary(
                onPressed: widget.close,
                label: l10n.cancel,
                tooltip: l10n.cancel,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// A reusable widget for entering the dose and time of a supplement.
class LogSupplementDoseBody extends StatefulWidget {
  final Supplement supplement;
  final double? initialDose;
  final DateTime? initialTimestamp;
  final String primaryLabel;
  final VoidCallback onCancel;
  final void Function(double dose, DateTime timestamp) onSubmit;

  const LogSupplementDoseBody({
    super.key,
    required this.supplement,
    this.initialDose,
    this.initialTimestamp,
    required this.primaryLabel,
    required this.onCancel,
    required this.onSubmit,
  });

  @override
  State<LogSupplementDoseBody> createState() => _LogSupplementDoseBodyState();
}

class _LogSupplementDoseBodyState extends State<LogSupplementDoseBody> {
  final _key = GlobalKey<LogSupplementDialogContentState>();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LogSupplementDialogContent(
          key: _key,
          supplement: widget.supplement,
          initialDose: widget.initialDose,
          initialTimestamp: widget.initialTimestamp,
        ),
        const SizedBox(height: DesignConstants.spacingM),
        Row(
          children: [
            Expanded(
              child: AppButton.secondary(
                onPressed: widget.onCancel,
                label: l10n.cancel,
                tooltip: l10n.cancel,
              ),
            ),
            const SizedBox(width: DesignConstants.spacingM),
            Expanded(
              child: AppButton.primary(
                onPressed: () {
                  final st = _key.currentState;
                  if (st == null) return;
                  final dose = double.tryParse(
                    st.doseText.replaceAll(',', '.'),
                  );
                  if (dose == null || !dose.isFinite || dose <= 0) return;
                  widget.onSubmit(dose, st.selectedDateTime);
                },
                label: widget.primaryLabel,
                tooltip: widget.primaryLabel,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
