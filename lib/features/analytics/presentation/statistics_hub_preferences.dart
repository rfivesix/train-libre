import 'package:shared_preferences/shared_preferences.dart';

/// Stable identifiers for the cards that can appear in the statistics hub.
enum StatisticsHubCardId {
  anyChart('anyChart', 'explore'),
  steps('steps', 'activity'),
  sleep('sleep', 'recovery'),
  pulse('pulse', 'recovery'),
  recoveryReadiness('recoveryReadiness', 'recovery'),
  bodyNutrition('bodyNutrition', 'body'),
  bodyMeasurements('bodyMeasurements', 'body'),
  consistency('consistency', 'training'),
  performance('performance', 'training'),
  muscleGroups('muscleGroups', 'training'),
  macros('macros', 'nutrition'),
  water('water', 'nutrition'),
  micronutrients('micronutrients', 'nutrition');

  const StatisticsHubCardId(this.storageId, this.categoryId);

  final String storageId;
  final String categoryId;

  static StatisticsHubCardId? fromStorageId(String value) {
    for (final card in values) {
      if (card.storageId == value) return card;
    }
    return null;
  }
}

class StatisticsHubPreferences {
  static const _key = 'statistics_hub_pinned_cards_v2';

  static const defaultPinnedCards = <StatisticsHubCardId>[
    StatisticsHubCardId.anyChart,
    StatisticsHubCardId.bodyNutrition,
    StatisticsHubCardId.bodyMeasurements,
    StatisticsHubCardId.macros,
    StatisticsHubCardId.consistency,
    StatisticsHubCardId.muscleGroups,
    StatisticsHubCardId.performance,
  ];

  static const _previousDefaultPinnedCardsList = <List<String>>[
    ['steps', 'sleep', 'bodyNutrition', 'consistency'],
    [
      'bodyNutrition',
      'bodyMeasurements',
      'macros',
      'consistency',
      'muscleGroups',
      'performance',
    ],
  ];

  static Future<List<StatisticsHubCardId>> loadPinnedCards() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_key);
    if (stored == null || _matchesPreviousDefaults(stored)) {
      return List<StatisticsHubCardId>.of(defaultPinnedCards);
    }
    // Keep newly introduced cards available in the add list, without pinning
    // them automatically for users who already customized their hub.
    final cards = <StatisticsHubCardId>[];
    for (final storedId in stored) {
      final card = StatisticsHubCardId.fromStorageId(storedId);
      if (card != null && !cards.contains(card)) cards.add(card);
    }
    return cards;
  }

  static bool _matchesPreviousDefaults(List<String> stored) {
    for (final previous in _previousDefaultPinnedCardsList) {
      if (stored.length != previous.length) continue;
      var matches = true;
      for (var i = 0; i < stored.length; i++) {
        if (stored[i] != previous[i]) {
          matches = false;
          break;
        }
      }
      if (matches) return true;
    }
    return false;
  }

  static Future<void> savePinnedCards(List<StatisticsHubCardId> cards) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      cards.map((card) => card.storageId).toList(growable: false),
    );
  }
}
