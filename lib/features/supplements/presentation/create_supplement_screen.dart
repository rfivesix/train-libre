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

/// A screen for creating or editing a supplement definition.
class CreateSupplementScreen extends StatefulWidget {
  /// The supplement to edit, or null if creating a new one.
  final Supplement? supplementToEdit;
  final Supplement? initialSupplement;
  final String? trackingBasisNote;
  final SupplementRepository? repository;

  const CreateSupplementScreen({
    super.key,
    this.supplementToEdit,
    this.initialSupplement,
    this.trackingBasisNote,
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
  String _scheduleKind = 'daily';
  int _weekdays = 1;
  DateTime _startDate = DateTime.now();
  final _intervalController = TextEditingController(text: '2');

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
      _scheduleKind = s.schedule.kind;
      _weekdays = s.schedule.weekdays == 0 ? 1 : s.schedule.weekdays;
      _startDate = s.schedule.startDate ?? DateTime.now();
      _intervalController.text =
          (s.schedule.intervalDays > 1 ? s.schedule.intervalDays : 2)
              .toString();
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

  Future<void> _loadCreatineAmount() async {
    final weight = await ProfileLocalDataSource.instance.getLatestWeightBefore(
      DateTime.now(),
    );
    if (!mounted || weight == null || !weight.isFinite || weight <= 0) return;
    setState(
      () =>
          _calculatedCreatine = double.parse((weight * 0.1).toStringAsFixed(2)),
    );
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
        (_doseController.text != '0.0' && _doseController.text != '0')) {
      return;
    }
    final amount = double.parse((weight * 0.1).toStringAsFixed(2));
    setState(() {
      _unit = 'g';
      _calculatedCreatine = amount;
      _doseController.text = amount.toString();
      _goalController.text = amount.toString();
    });
  }

  Future<void> _saveSupplement() async {
    if (!_formKey.currentState!.validate()) return;

    final editing = _isEditing ? widget.supplementToEdit : null;
    final bool isBuiltinCaffeine =
        (editing?.isBuiltin == true) && (editing?.code == 'caffeine');

    // Einheit festlegen/absichern
    String unitToSave = isBuiltinCaffeine ? 'mg' : _unit;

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
      unit: unitToSave,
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
      isTracked: _isTracked,
      schedule: SupplementSchedule(
        kind: _scheduleKind,
        weekdays: _weekdays,
        intervalDays: int.tryParse(_intervalController.text) ?? 1,
        startDate: DateTime(_startDate.year, _startDate.month, _startDate.day),
      ),
      isInOverview: editing?.isInOverview ?? true,
    );

    if (_isEditing) {
      await _repository.updateSupplement(newSupplement);
    } else {
      await _repository.insertSupplement(newSupplement);
    }

    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // New: determine caffeine lock
    final s = widget.supplementToEdit;
    final isCaffeine = (s ?? widget.initialSupplement)?.isCaffeine ?? false;
    final bool isBuiltinCaffeine =
        (s?.isBuiltin == true) && (s?.code == 'caffeine');
    final double topPadding =
        MediaQuery.of(context).padding.top + kToolbarHeight;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlobalAppBar(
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
      body: SingleChildScrollView(
        padding: DesignConstants.cardPadding.copyWith(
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
                      onChanged: isBuiltinCaffeine
                          ? null
                          : (val) {
                              if (val == null) return;
                              setState(() {
                                if (compatibleSupplementUnits(_unit, val)) {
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
                                }
                                _unit = val;
                              });
                            },
                      decoration: InputDecoration(
                        labelText: l10n.unitLabel,
                        isDense: true, // optional, macht's kompakter
                        helperText: isBuiltinCaffeine
                            ? l10n.caffeineUnitLocked
                            : null,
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
              const SizedBox(height: DesignConstants.spacingXL),
              PlatformAdaptiveSwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.currentlyTracking),
                subtitle: Text(l10n.currentlyTrackingDesc),
                value: _isTracked,
                onChanged: (val) {
                  setState(() {
                    _isTracked = val;
                  });
                },
              ),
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
    _intervalController.dispose();
    super.dispose();
  }

  Widget _buildSchedule(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PlatformAdaptiveDropdownFormField<String>(
          initialValue: _scheduleKind,
          decoration: InputDecoration(labelText: l.suppSchedule),
          items: [
            DropdownMenuItem(value: 'daily', child: Text(l.suppScheduleDaily)),
            DropdownMenuItem(
              value: 'weekdays',
              child: Text(l.suppScheduleWeekdays),
            ),
            DropdownMenuItem(
              value: 'interval',
              child: Text(l.suppScheduleInterval),
            ),
            DropdownMenuItem(
              value: 'as_needed',
              child: Text(l.suppScheduleAsNeeded),
            ),
          ],
          onChanged: (value) =>
              setState(() => _scheduleKind = value ?? 'daily'),
        ),
        if (_scheduleKind == 'weekdays') ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: List.generate(7, (i) {
              final bit = 1 << i;
              return FilterChip(
                label: Text(
                  DateFormat.E(locale).format(DateTime(2024, 1, 1 + i)),
                ),
                selected: (_weekdays & bit) != 0,
                onSelected: (selected) => setState(() {
                  // Keep at least one day selected.
                  if (selected) {
                    _weekdays |= bit;
                  } else if (_weekdays != bit) {
                    _weekdays &= ~bit;
                  }
                }),
              );
            }),
          ),
        ],
        if (_scheduleKind == 'interval') ...[
          const SizedBox(height: 12),
          TextFormField(
            controller: _intervalController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l.suppScheduleEveryDays),
            validator: (value) {
              final n = int.tryParse(value ?? '');
              return n == null || n < 1 ? l.suppSchedulePositiveInteger : null;
            },
          ),
          TextButton(
            onPressed: () async {
              final date = await showAdaptiveDatePicker(
                context: context,
                initialDate: _startDate,
                firstDate: DateTime(1900),
                lastDate: DateTime(2100),
              );
              if (date != null && mounted) setState(() => _startDate = date);
            },
            child: Text(
              '${l.suppScheduleStartDate}: ${DateFormat.yMd(locale).format(_startDate)}',
            ),
          ),
        ],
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
        if (isNumeric &&
            value != null &&
            value.isNotEmpty &&
            double.tryParse(value.replaceAll(',', '.')) == null) {
          return l10n.validatorPleaseEnterNumber;
        }
        return null;
      },
    );
  }
}
