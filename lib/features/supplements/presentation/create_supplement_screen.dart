// lib/features/supplements/presentation/create_supplement_screen.dart
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../domain/models/supplement_schedule.dart';
import '../../profile/data/sources/profile_local_data_source.dart';

import '../domain/repositories/supplement_repository.dart';
import '../data/supplement_repository_impl.dart';
import '../data/sources/supplement_local_data_source.dart';
import '../domain/models/supplement.dart';
import '../../../generated/app_localizations.dart';
import '../../../util/design_constants.dart';
import '../../../util/util_convert.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../../widgets/common/common.dart';
import '../../../widgets/common/app_button.dart';
import '../../app/presentation/widgets/glass_bottom_menu.dart';

/// A screen for creating or editing a supplement definition.
class CreateSupplementScreen extends StatefulWidget {
  /// The supplement to edit, or null if creating a new one.
  final Supplement? supplementToEdit;
  final Supplement? initialSupplement;
  final String? trackingBasisNote;
  final bool asSheet;
  final SupplementRepository? repository;

  const CreateSupplementScreen({
    super.key,
    this.supplementToEdit,
    this.initialSupplement,
    this.trackingBasisNote,
    this.asSheet = false,
    this.repository,
  });

  @override
  State<CreateSupplementScreen> createState() => _CreateSupplementScreenState();
}

class _CreateSupplementScreenState extends State<CreateSupplementScreen> {
  late final SupplementRepository _repository =
      widget.repository ??
      SupplementRepositoryImpl(
        localDataSource: SupplementLocalDataSource.instance,
      );
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _doseController = TextEditingController();
  final _goalController = TextEditingController();
  final _limitController = TextEditingController();
  final _notesController = TextEditingController();

  late final l10n = AppLocalizations.of(context)!;

  bool get _isEditing => widget.supplementToEdit != null;

  late String _unit;
  late bool _isTracked;
  double? _calculatedCreatine;

  bool get _creatineSelected =>
      _unit == 'g' &&
      _calculatedCreatine != null &&
      double.tryParse(_goalController.text.replaceAll(',', '.')) ==
          _calculatedCreatine;

  void _refreshCreatineSelection() {
    if (mounted) setState(() {});
  }

  String _initialDose = '';
  bool _doseFollowsGoal = true;
  bool _saving = false;
  int _weekdays = 127;
  SupplementSchedule? _originalSchedule;

  @override
  void initState() {
    super.initState();
    if (_isEditing || widget.initialSupplement != null) {
      final s = widget.supplementToEdit ?? widget.initialSupplement!;
      _nameController.text = s.name;
      _doseController.text = s.defaultDose.toString();
      _initialDose = _doseController.text;
      _doseFollowsGoal = s.dailyGoal == null
          ? s.defaultDose == 0
          : s.defaultDose == s.dailyGoal;
      _goalController.text = s.dailyGoal?.toString() ?? '';
      _limitController.text = s.dailyLimit?.toString() ?? '';
      _notesController.text = s.notes ?? '';
      _unit = normalizeSupplementUnit(s.unit);
      _isTracked = s.isTracked;
      _originalSchedule = s.schedule;
      _weekdays = !s.isTracked || s.schedule.kind == 'as_needed'
          ? 0
          : s.schedule.kind == 'weekdays'
          ? s.schedule.weekdays
          : s.schedule.kind == 'interval'
          ? 0
          : 127;
      if (!_isEditing && s.isCreatine && s.defaultDose == 0) {
        _calculateCreatine(automatic: true);
      }
    } else {
      _unit = 'mg'; // Default for new entries
      _isTracked = true; // Default to tracked
    }
    _goalController.addListener(_refreshCreatineSelection);
    if ((widget.supplementToEdit ?? widget.initialSupplement)?.isCreatine ==
            true &&
        (_isEditing || widget.initialSupplement!.defaultDose != 0)) {
      _loadCreatineAmount();
    }
  }

  // App-specific calculator reviewed by the project owner on 2026-12-14.
  // Catalog templates have a separate approval process.
  static double _creatineAmount(double weightKg) =>
      double.parse((weightKg * 0.1).toStringAsFixed(2));

  Future<void> _loadCreatineAmount() async {
    final weight = await ProfileLocalDataSource.instance.getLatestWeightBefore(
      DateTime.now(),
    );
    if (!mounted || weight == null || !weight.isFinite || weight <= 0) return;
    setState(() => _calculatedCreatine = _creatineAmount(weight));
  }

  Future<void> _calculateCreatine({bool automatic = false}) async {
    final weight = await ProfileLocalDataSource.instance.getLatestWeightBefore(
      DateTime.now(),
    );
    if (!mounted) return;
    if (weight == null || !weight.isFinite || weight <= 0) {
      if (!automatic) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.suppCreatineNoWeight)));
      }
      return;
    }
    if (automatic &&
        (_goalController.text.isNotEmpty ||
            _doseController.text != _initialDose)) {
      return;
    }
    final amount = _creatineAmount(weight);
    setState(() {
      _unit = 'g';
      _calculatedCreatine = amount;
      _doseController.text = amount.toString();
      _goalController.text = amount.toString();
    });
  }

  Future<void> _saveSupplement() async {
    if (_saving || !_formKey.currentState!.validate()) return;

    final editing = _isEditing ? widget.supplementToEdit : null;
    final goal = double.tryParse(_goalController.text.replaceAll(',', '.'));
    final enteredDose =
        double.tryParse(_doseController.text.replaceAll(',', '.')) ?? 0;
    final dose =
        _doseFollowsGoal && _doseController.text == _initialDose && goal != null
        ? goal
        : enteredDose;
    final newSupplement = Supplement(
      id: editing?.id,
      code: editing?.code ?? widget.initialSupplement?.code,
      name: _nameController.text.trim(),
      defaultDose: dose,
      unit: _unit,
      dailyGoal: _goalController.text.trim().isEmpty
          ? null
          : double.tryParse(_goalController.text.replaceAll(',', '.')),
      dailyLimit: _limitController.text.trim().isEmpty
          ? null
          : double.tryParse(_limitController.text.replaceAll(',', '.')),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      isBuiltin: editing?.isBuiltin ?? false,
      isTracked:
          (editing ?? widget.initialSupplement)?.isCaffeine == true ||
              _originalSchedule?.kind == 'interval'
          ? _isTracked
          : _weekdays != 0,
      schedule:
          _originalSchedule ??
          (_weekdays == 127
              ? const SupplementSchedule()
              : _weekdays == 0
              ? const SupplementSchedule(kind: 'as_needed')
              : SupplementSchedule(kind: 'weekdays', weekdays: _weekdays)),
      isInOverview: editing?.isInOverview ?? true,
    );

    _saving = true;
    try {
      if (_isEditing) {
        await _repository.updateSupplement(newSupplement);
      } else {
        await _repository.insertSupplement(newSupplement);
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      debugPrint('Supplement save failed: $error');
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.operationNotAllowed)));
      }
    } finally {
      _saving = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final s = widget.supplementToEdit;
    final isCaffeine = (s ?? widget.initialSupplement)?.isCaffeine ?? false;
    final double topPadding =
        MediaQuery.of(context).padding.top + kToolbarHeight;

    return Scaffold(
      backgroundColor: widget.asSheet ? Colors.transparent : null,
      extendBodyBehindAppBar: !widget.asSheet,
      appBar: widget.asSheet
          ? null
          : GlobalAppBar(
              title: _isEditing ? l10n.edit : l10n.createSupplementTitle,
              actions: [
                TextButton(
                  onPressed: _saveSupplement,
                  child: Text(
                    l10n.save,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: widget.asSheet
          ? Padding(
              padding: const EdgeInsets.only(
                top: DesignConstants.spacingM,
                bottom: DesignConstants.spacingS,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: AppButton.secondary(
                      onPressed: () => Navigator.of(context).pop(),
                      label: l10n.cancel,
                      tooltip: l10n.cancel,
                    ),
                  ),
                  const SizedBox(width: DesignConstants.spacingM),
                  Expanded(
                    child: AppButton.primary(
                      onPressed: _saveSupplement,
                      label: l10n.save,
                      tooltip: l10n.save,
                    ),
                  ),
                ],
              ),
            )
          : null,
      body: SingleChildScrollView(
        padding: widget.asSheet
            ? const EdgeInsets.only(
                top: DesignConstants.spacingS,
                bottom: DesignConstants.spacingM,
              )
            : DesignConstants.cardPadding.copyWith(
                top: DesignConstants.cardPadding.top + topPadding,
              ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTextField(
                _nameController,
                l10n.supplementNameLabel,
                isRequired: true,
              ),
              if ((widget.supplementToEdit ?? widget.initialSupplement)
                      ?.isCreatine ==
                  true)
                Padding(
                  padding: const EdgeInsets.only(top: DesignConstants.spacingM),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ActionChip(
                      backgroundColor: _creatineSelected
                          ? Theme.of(context).colorScheme.primary
                          : null,
                      labelStyle: _creatineSelected
                          ? TextStyle(
                              color: Theme.of(context).colorScheme.onPrimary,
                            )
                          : null,
                      label: Text(l10n.suppCreatineCalculate),
                      onPressed: _calculateCreatine,
                    ),
                  ),
                ),
              const SizedBox(height: DesignConstants.spacingL),
              if (widget.trackingBasisNote != null &&
                  widget.trackingBasisNote!.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(DesignConstants.spacingM),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(
                      DesignConstants.borderRadiusM,
                    ),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant
                          .withValues(alpha: 0.6),
                    ),
                  ),
                  child: Text(
                    widget.trackingBasisNote!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                const SizedBox(height: DesignConstants.spacingM),
              ],
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      isCaffeine ? _limitController : _goalController,
                      isCaffeine ? l10n.dailyLimitLabel : l10n.dailyGoalLabel,
                      isNumeric: true,
                    ),
                  ),
                  const SizedBox(width: DesignConstants.spacingM),

                  // <- Important: constrain this.
                  Expanded(
                    child: PlatformAdaptiveDropdownFormField<String>(
                      initialValue: _unit,
                      items:
                          [
                                ...allowedUnits,
                                if (!allowedUnits.contains(_unit)) _unit,
                              ]
                              .map(
                                (u) => DropdownMenuItem<String>(
                                  value: u,
                                  child: Text(u),
                                ),
                              )
                              .toList(),
                      onChanged: isCaffeine
                          ? null
                          : (val) {
                              if (val == null) return;
                              setState(() {
                                if (compatibleSupplementUnits(_unit, val)) {
                                  final unchangedDose =
                                      _doseController.text == _initialDose;
                                  for (final controller in [
                                    _doseController,
                                    _goalController,
                                    _limitController,
                                  ]) {
                                    final value = double.tryParse(
                                      controller.text.replaceAll(',', '.'),
                                    );
                                    if (value != null) {
                                      controller.text = convert(
                                        value,
                                        normalizeSupplementUnit(_unit),
                                        normalizeSupplementUnit(val),
                                      ).toString();
                                    }
                                  }
                                  if (unchangedDose) {
                                    _initialDose = _doseController.text;
                                  }
                                }
                                _unit = val;
                              });
                            },
                      decoration: InputDecoration(
                        labelText: l10n.unitLabel,
                        isDense: true, // optional, macht's kompakter
                        helperText: isCaffeine ? l10n.caffeineUnitLocked : null,
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return l10n.fieldRequired;
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: DesignConstants.spacingL),
              ExpansionTile(
                title: Text(l10n.suppExtraSettings),
                textColor: Theme.of(context).colorScheme.onSurface,
                collapsedTextColor: Theme.of(context).colorScheme.onSurface,
                iconColor: Theme.of(context).colorScheme.onSurfaceVariant,
                collapsedIconColor: Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant,
                childrenPadding: const EdgeInsets.only(
                  top: DesignConstants.spacingM,
                ),
                initiallyExpanded:
                    (_limitController.text.isNotEmpty && !isCaffeine) ||
                    (_goalController.text.isNotEmpty && isCaffeine) ||
                    !_doseFollowsGoal,
                children: [
                  _buildTextField(
                    _doseController,
                    l10n.defaultDoseLabel,
                    isNumeric: true,
                  ),
                  const SizedBox(height: DesignConstants.spacingL),
                  _buildTextField(
                    isCaffeine ? _goalController : _limitController,
                    isCaffeine ? l10n.dailyGoalLabel : l10n.dailyLimitLabel,
                    isNumeric: true,
                  ),
                ],
              ),
              const SizedBox(height: DesignConstants.spacingL),
              if (!((widget.supplementToEdit ?? widget.initialSupplement)
                      ?.isCaffeine ??
                  false)) ...[
                _buildSchedule(context),
                const SizedBox(height: DesignConstants.spacingL),
              ],
              _buildTextField(_notesController, l10n.notesLabel, maxLines: 3),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _doseController.dispose();
    _goalController.removeListener(_refreshCreatineSelection);
    _goalController.dispose();
    _limitController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Widget _buildSchedule(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.suppSchedule, style: Theme.of(context).textTheme.titleSmall),
        if (_originalSchedule?.kind == 'interval')
          Text('${l.suppScheduleEveryDays} ${_originalSchedule!.intervalDays}'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            ChoiceChip(
              label: Text(l.suppScheduleDaily),
              showCheckmark: false,
              selectedColor: Theme.of(context).colorScheme.primary,
              labelStyle: TextStyle(
                color: _weekdays == 127
                    ? Theme.of(context).colorScheme.onPrimary
                    : Theme.of(context).colorScheme.onSurface,
              ),
              selected: _weekdays == 127,
              onSelected: (selected) => setState(() {
                _originalSchedule = null;
                _weekdays = selected ? 127 : 0;
              }),
            ),
            for (var i = 0; i < 7; i++)
              ChoiceChip(
                showCheckmark: false,
                selectedColor: Theme.of(context).colorScheme.primary,
                labelStyle: TextStyle(
                  color: _weekdays != 127 && (_weekdays & (1 << i)) != 0
                      ? Theme.of(context).colorScheme.onPrimary
                      : Theme.of(context).colorScheme.onSurface,
                ),
                label: Text(
                  DateFormat.E(locale).format(DateTime(2024, 1, 1 + i)),
                ),
                selected: _weekdays != 127 && (_weekdays & (1 << i)) != 0,
                onSelected: (selected) => setState(() {
                  _originalSchedule = null;
                  if (_weekdays == 127) {
                    _weekdays = 1 << i;
                  } else if (selected) {
                    _weekdays |= 1 << i;
                  } else {
                    _weekdays &= ~(1 << i);
                  }
                }),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    bool isRequired = false,
    bool isNumeric = false,
    int? maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      keyboardType: isNumeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      maxLines: maxLines,
      validator: (value) {
        if (isRequired && (value == null || value.trim().isEmpty)) {
          return l10n.validatorPleaseEnterName;
        }
        if (isNumeric && value != null && value.isNotEmpty) {
          final number = double.tryParse(value.replaceAll(',', '.'));
          if (number == null || !number.isFinite || number < 0) {
            return l10n.validatorPleaseEnterNumber;
          }
        }
        return null;
      },
    );
  }
}

Future<bool?> showSupplementEditor(
  BuildContext context, {
  Supplement? supplementToEdit,
  Supplement? initialSupplement,
  String? trackingBasisNote,
  required SupplementRepository repository,
}) => showGlassBottomMenu<bool>(
  context: context,
  title: supplementToEdit == null
      ? AppLocalizations.of(context)!.suppAddStack
      : AppLocalizations.of(context)!.edit,
  contentBuilder: (context, close) => SizedBox(
    height: MediaQuery.sizeOf(context).height * 0.7,
    child: CreateSupplementScreen(
      asSheet: true,
      supplementToEdit: supplementToEdit,
      initialSupplement: initialSupplement,
      trackingBasisNote: trackingBasisNote,
      repository: repository,
    ),
  ),
);
