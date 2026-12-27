import 'package:uuid/uuid.dart';

/// Stable option names are shared across languages. Only this allowlist is sent.
enum SurveyField {
  uses,
  primary,
  layout,
  priorities,
  watch,
  watchActions,
  friends,
  sharing,
  discovering,
  people,
  publishing,
  ai,
  price,
  statistics,
  design,
  motivation,
  rating,
}

class SurveyResponse {
  final String id = const Uuid().v4();
  final _answers = <SurveyField, List<String>>{};
  String other = '';
  String note = '';

  List<String> values(SurveyField field) =>
      List.unmodifiable(_answers[field] ?? const <String>[]);
  bool has(SurveyField field, String choice) =>
      _answers[field]?.contains(choice) ?? false;
  bool get wantsWatch => (_answers[SurveyField.watch] ?? []).any(
    (v) => v != 'never' && v != 'later',
  );
  bool get wantsPaidAi => has(SurveyField.ai, 'paid');

  void toggle(SurveyField field, String option) {
    final list = _answers.putIfAbsent(field, () => []);
    final multiple = const {
      SurveyField.uses,
      SurveyField.watchActions,
      SurveyField.motivation,
      SurveyField.priorities,
    }.contains(field);
    if (!list.remove(option)) {
      if (!multiple || option == 'none') list.clear();
      list.remove('none');
      list.add(option);
    }
    if (field == SurveyField.uses) {
      _answers[SurveyField.primary]?.removeWhere((id) => !list.contains(id));
      if (!list.contains('other')) other = '';
    }
    if (!wantsWatch) _answers.remove(SurveyField.watchActions);
    if (!wantsPaidAi) _answers.remove(SurveyField.price);
  }

  void moveUp(int index) {
    final list = _answers[SurveyField.priorities]!;
    list.insert(index - 1, list.removeAt(index));
  }

  Map<String, Object> get properties {
    final result = <String, Object>{};
    for (final entry in _answers.entries) {
      final choices = entry.value;
      if (choices.isEmpty) continue;
      switch (entry.key) {
        case SurveyField.priorities:
          for (final (i, option) in choices.indexed) {
            result['priority_${i + 1}'] = option;
          }
        case SurveyField.uses:
        case SurveyField.watchActions:
        case SurveyField.motivation:
          result[entry.key.name] = List<String>.of(choices);
        case SurveyField.rating:
          result['rating'] = int.parse(choices.single);
        default:
          result[entry.key.name] = choices.single;
      }
    }
    final uses = values(SurveyField.uses);
    if (uses.length == 1) result['primary'] = uses.single;
    if (has(SurveyField.uses, 'other') && other.trim().isNotEmpty) {
      result['other_use'] = other.trim();
    }
    if (note.trim().isNotEmpty) result['comment'] = note.trim();
    return result;
  }
}
