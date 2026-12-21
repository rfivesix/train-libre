// lib/features/exercise_catalog/domain/exercise_search_engine.dart
import 'exercise_search_concepts.dart';
import 'exercise_search_index.dart';
import 'models/exercise.dart';

enum _MatchLayer {
  lexical,
  semanticPrimary,
  semanticSecondary,
  fuzzy,
}

class _TokenPlan {
  final String token;
  final bool isShortAcronym;
  final List<String> synonymPhrases;
  final Set<String> muscleGroups;
  final Set<String> forceVectors;
  final Set<String> movementPatterns;
  final Set<String> equipmentIds;
  final Set<String> mechanics;
  final Set<String> lateralities;
  final Set<String> difficulties;
  final Set<String> usageTags;
  final Set<String> modalities;
  final List<({String key, int distance})> fuzzyConceptKeys;

  const _TokenPlan({
    required this.token,
    required this.isShortAcronym,
    required this.synonymPhrases,
    required this.muscleGroups,
    required this.forceVectors,
    required this.movementPatterns,
    required this.equipmentIds,
    required this.mechanics,
    required this.lateralities,
    required this.difficulties,
    required this.usageTags,
    required this.modalities,
    required this.fuzzyConceptKeys,
  });

  factory _TokenPlan.build(String token) {
    final isShort = ExerciseSearchConcepts.shortAcronyms.contains(token);
    final synonyms =
        ExerciseSearchConcepts.exerciseSynonyms[token] ?? const <String>[];

    final fuzzyKeys = <({String key, int distance})>[];
    if (token.length >= 4) {
      final maxDist = token.length <= 6 ? 1 : 2;
      for (final conceptKey in ExerciseSearchConcepts.allConceptKeys) {
        if (conceptKey == token) continue;
        if ((conceptKey.length - token.length).abs() > maxDist) continue;
        final d = ExerciseSearchNormalization.damerauLevenshtein(
          token,
          conceptKey,
          maxDistance: maxDist,
        );
        if (d <= maxDist) {
          fuzzyKeys.add((key: conceptKey, distance: d));
        }
      }
      fuzzyKeys.sort((a, b) => a.distance.compareTo(b.distance));
    }

    return _TokenPlan(
      token: token,
      isShortAcronym: isShort,
      synonymPhrases: synonyms,
      muscleGroups:
          ExerciseSearchConcepts.muscleGroupsByTerm[token] ?? const <String>{},
      forceVectors:
          ExerciseSearchConcepts.forceVectorsByTerm[token] ?? const <String>{},
      movementPatterns:
          ExerciseSearchConcepts.movementPatternsByTerm[token] ??
          const <String>{},
      equipmentIds:
          ExerciseSearchConcepts.equipmentByTerm[token] ?? const <String>{},
      mechanics:
          ExerciseSearchConcepts.mechanicsByTerm[token] ?? const <String>{},
      lateralities:
          ExerciseSearchConcepts.lateralitiesByTerm[token] ?? const <String>{},
      difficulties:
          ExerciseSearchConcepts.difficultiesByTerm[token] ?? const <String>{},
      usageTags:
          ExerciseSearchConcepts.usageTagsByTerm[token] ?? const <String>{},
      modalities:
          ExerciseSearchConcepts.modalitiesByTerm[token] ?? const <String>{},
      fuzzyConceptKeys: fuzzyKeys,
    );
  }
}

class _TokenEval {
  final _MatchLayer layer;
  final int subScore;

  const _TokenEval(this.layer, this.subScore);
}

class _ScoredCandidate {
  final ExerciseSearchEntry entry;
  final String displayName;
  final ExerciseHistoryStats history;
  final String? pinnedNote;

  /// Lower tier = stronger match (0 = exact preferred name ... 7 = OR fallback).
  final int tier;
  final int matchedTokenCount;
  final int subScore;

  const _ScoredCandidate({
    required this.entry,
    required this.displayName,
    required this.history,
    required this.pinnedNote,
    required this.tier,
    required this.matchedTokenCount,
    required this.subScore,
  });
}

/// Pure-Dart intelligent search & ranking engine over [ExerciseSearchEntry]s.
///
/// Combines exact/prefix/substring/synonym name matching across all catalog
/// languages with semantic matching over categories, primary/secondary muscles,
/// force vectors (`push`/`pull`/`static`), movement patterns, equipment,
/// classification axes, usage tags, and bounded typo tolerance.
abstract final class ExerciseSearchEngine {
  static const int defaultLimit = 200;

  static List<Exercise> search({
    required List<ExerciseSearchEntry> entries,
    required String query,
    required List<String> localeChain,
    required ExerciseDynamicOverlay overlay,
    List<String> selectedCategories = const [],
    List<String> equipmentIds = const [],
    List<String> usageTags = const [],
    List<String> difficulties = const [],
    List<String> mechanics = const [],
    List<String> lateralities = const [],
    bool onlyPerformed = false,
    int limit = defaultLimit,
  }) {
    if (limit <= 0) return const [];

    final categorySet = selectedCategories.toSet();
    final equipmentSet = equipmentIds.toSet();
    final usageTagSet = usageTags.toSet();
    final difficultySet = difficulties.toSet();
    final mechanicSet = mechanics.toSet();
    final lateralitySet = lateralities.toSet();

    // 1. Apply hard filter-sheet constraints first.
    final filtered = <({
      ExerciseSearchEntry entry,
      String bestLang,
      String displayName,
      ExerciseHistoryStats history,
      String? pinnedNote,
    })>[];

    for (final entry in entries) {
      if (categorySet.isNotEmpty && !categorySet.contains(entry.categoryName)) {
        continue;
      }
      if (equipmentSet.isNotEmpty &&
          !entry.primaryEquipmentIds.any(equipmentSet.contains)) {
        continue;
      }
      if (usageTagSet.isNotEmpty &&
          !entry.usageTags.any(usageTagSet.contains)) {
        continue;
      }
      if (difficultySet.isNotEmpty &&
          (entry.difficulty == null ||
              !difficultySet.contains(entry.difficulty))) {
        continue;
      }
      if (mechanicSet.isNotEmpty &&
          (entry.mechanic == null || !mechanicSet.contains(entry.mechanic))) {
        continue;
      }
      if (lateralitySet.isNotEmpty &&
          (entry.laterality == null ||
              !lateralitySet.contains(entry.laterality))) {
        continue;
      }

      final bestText = entry.resolveBestText(localeChain);
      final bestLang = bestText?.key ?? '';
      final displayName = bestText?.value.name ?? '';
      final history = overlay.historyFor(entry, displayName);

      if (onlyPerformed && !history.hasHistory) {
        continue;
      }

      filtered.add((
        entry: entry,
        bestLang: bestLang,
        displayName: displayName,
        history: history,
        pinnedNote: overlay.pinnedNoteFor(entry.uuid),
      ));
    }

    final rawQuery = query.trim();
    if (rawQuery.isEmpty) {
      filtered.sort((a, b) {
        final histCmp = b.history.priorityScore.compareTo(
          a.history.priorityScore,
        );
        if (histCmp != 0) return histCmp;
        final customCmp = (b.entry.isCustom ? 1 : 0).compareTo(
          a.entry.isCustom ? 1 : 0,
        );
        if (customCmp != 0) return customCmp;
        return a.displayName.toLowerCase().compareTo(
          b.displayName.toLowerCase(),
        );
      });
      return filtered
          .take(limit)
          .map(
            (item) => item.entry.toExercise(
              localeChain,
              pinnedNote: item.pinnedNote,
              history: item.history,
            ),
          )
          .toList(growable: false);
    }

    // 2. Pass 1: all-token match on raw query.
    final pass1Norm = ExerciseSearchNormalization.normalize(rawQuery);
    final pass1Compact = ExerciseSearchNormalization.compact(rawQuery);
    final pass1Tokens = ExerciseSearchNormalization.tokenize(rawQuery);

    if (pass1Tokens.isEmpty) {
      return const [];
    }

    var candidates = _scorePass(
      filtered: filtered,
      queryNorm: pass1Norm,
      queryCompact: pass1Compact,
      tokens: pass1Tokens,
      requireAllTokens: true,
    );

    // 3. Pass 2: strip parenthetical qualifiers e.g. `(Maschine)`, `(Langhantel)`.
    if (candidates.isEmpty) {
      final stripped = ExerciseSearchNormalization.stripParentheses(rawQuery);
      if (stripped != rawQuery) {
        final pass2Norm = ExerciseSearchNormalization.normalize(stripped);
        final pass2Compact = ExerciseSearchNormalization.compact(stripped);
        final pass2Tokens = ExerciseSearchNormalization.tokenize(stripped);
        if (pass2Tokens.isNotEmpty) {
          candidates = _scorePass(
            filtered: filtered,
            queryNorm: pass2Norm,
            queryCompact: pass2Compact,
            tokens: pass2Tokens,
            requireAllTokens: true,
          );
        }
      }
    }

    // 4. Pass 3: flexible OR fallback across tokens (for multi-word queries
    //    where no single exercise matches every single word).
    if (candidates.isEmpty && pass1Tokens.length > 1) {
      final stripped = ExerciseSearchNormalization.stripParentheses(rawQuery);
      final pass3Norm = ExerciseSearchNormalization.normalize(stripped);
      final pass3Compact = ExerciseSearchNormalization.compact(stripped);
      final pass3Tokens = ExerciseSearchNormalization.tokenize(stripped);
      candidates = _scorePass(
        filtered: filtered,
        queryNorm: pass3Norm,
        queryCompact: pass3Compact,
        tokens: pass3Tokens.isNotEmpty ? pass3Tokens : pass1Tokens,
        requireAllTokens: false,
      );
    }

    candidates.sort((a, b) {
      final tierCmp = a.tier.compareTo(b.tier);
      if (tierCmp != 0) return tierCmp;
      final matchCountCmp = b.matchedTokenCount.compareTo(a.matchedTokenCount);
      if (matchCountCmp != 0) return matchCountCmp;
      final subCmp = b.subScore.compareTo(a.subScore);
      if (subCmp != 0) return subCmp;
      final histCmp = b.history.priorityScore.compareTo(
        a.history.priorityScore,
      );
      if (histCmp != 0) return histCmp;
      final customCmp = (b.entry.isCustom ? 1 : 0).compareTo(
        a.entry.isCustom ? 1 : 0,
      );
      if (customCmp != 0) return customCmp;
      return a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase());
    });

    return candidates
        .take(limit)
        .map(
          (c) => c.entry.toExercise(
            localeChain,
            pinnedNote: c.pinnedNote,
            history: c.history,
          ),
        )
        .toList(growable: false);
  }

  static List<_ScoredCandidate> _scorePass({
    required List<
      ({
        ExerciseSearchEntry entry,
        String bestLang,
        String displayName,
        ExerciseHistoryStats history,
        String? pinnedNote,
      })
    >
    filtered,
    required String queryNorm,
    required String queryCompact,
    required List<String> tokens,
    required bool requireAllTokens,
  }) {
    final plans = tokens.map(_TokenPlan.build).toList(growable: false);
    final results = <_ScoredCandidate>[];

    for (final item in filtered) {
      final entry = item.entry;
      final bestLang = item.bestLang;

      // Whole-query exact match checks (Tiers 0..2).
      final bestNormName = entry.normalizedNamesByLang[bestLang] ?? '';
      final bestCompName = entry.compactNamesByLang[bestLang] ?? '';
      final isExactPreferred =
          bestNormName == queryNorm || bestCompName == queryCompact;
      final isExactAnyLang =
          !isExactPreferred &&
          (entry.allNormalizedNames.contains(queryNorm) ||
              entry.allCompactNames.contains(queryCompact));
      final isExactSearchTerm =
          !isExactPreferred &&
          !isExactAnyLang &&
          (entry.allNormalizedSearchTerms.contains(queryNorm) ||
              entry.allCompactSearchTerms.contains(queryCompact));

      if (isExactPreferred || isExactAnyLang || isExactSearchTerm) {
        final exactTier = isExactPreferred
            ? 0
            : (isExactAnyLang ? 1 : 2);
        results.add(
          _ScoredCandidate(
            entry: entry,
            displayName: item.displayName,
            history: item.history,
            pinnedNote: item.pinnedNote,
            tier: exactTier,
            matchedTokenCount: plans.length,
            subScore: 1000,
          ),
        );
        continue;
      }

      var matchedCount = 0;
      var hasLexical = false;
      var hasSemanticPrimary = false;
      var hasSemanticSecondary = false;
      var hasFuzzy = false;
      var totalSubScore = 0;
      var missedRequired = false;

      for (final plan in plans) {
        final eval = _evaluateToken(entry, bestLang, plan);
        if (eval == null) {
          if (requireAllTokens) {
            missedRequired = true;
            break;
          }
          continue;
        }
        matchedCount++;
        totalSubScore += eval.subScore;
        switch (eval.layer) {
          case _MatchLayer.lexical:
            hasLexical = true;
          case _MatchLayer.semanticPrimary:
            hasSemanticPrimary = true;
          case _MatchLayer.semanticSecondary:
            hasSemanticSecondary = true;
          case _MatchLayer.fuzzy:
            hasFuzzy = true;
        }
      }

      if (missedRequired || matchedCount == 0) continue;

      final int tier;
      if (!requireAllTokens) {
        tier = 7;
      } else if (hasFuzzy) {
        tier = 6;
      } else if (hasSemanticSecondary) {
        tier = 5;
      } else if (hasSemanticPrimary) {
        // Hybrid (name + attribute) or pure semantic primary (category/muscle/force/equipment)
        tier = 4;
      } else if (hasLexical) {
        tier = 3;
      } else {
        tier = 6;
      }

      // Give a small prefix bonus on preferred language full name.
      var finalSubScore = totalSubScore;
      if (bestNormName.startsWith(queryNorm)) {
        finalSubScore += 25;
      } else if (entry.allNormalizedNames.any((n) => n.startsWith(queryNorm))) {
        finalSubScore += 10;
      }

      results.add(
        _ScoredCandidate(
          entry: entry,
          displayName: item.displayName,
          history: item.history,
          pinnedNote: item.pinnedNote,
          tier: tier,
          matchedTokenCount: matchedCount,
          subScore: finalSubScore,
        ),
      );
    }

    return results;
  }

  static _TokenEval? _evaluateToken(
    ExerciseSearchEntry entry,
    String bestLang,
    _TokenPlan plan,
  ) {
    final t = plan.token;

    // 1. Lexical checks on preferred language name.
    final prefName = entry.normalizedNamesByLang[bestLang] ?? '';
    final prefCompact = entry.compactNamesByLang[bestLang] ?? '';
    final prefTokens = entry.nameTokensByLang[bestLang] ?? const <String>[];

    if (prefTokens.contains(t)) {
      return _TokenEval(
        _MatchLayer.lexical,
        prefName.startsWith(t) ? 105 : 100,
      );
    }
    if (!plan.isShortAcronym &&
        (prefName.startsWith(t) ||
            prefCompact.startsWith(t) ||
            prefTokens.any((w) => w.startsWith(t)))) {
      return _TokenEval(_MatchLayer.lexical, prefName.startsWith(t) ? 98 : 94);
    }

    // 2. Lexical checks across all catalog languages.
    if (entry.allNameTokens.contains(t)) {
      return const _TokenEval(_MatchLayer.lexical, 90);
    }
    if (!plan.isShortAcronym &&
        (entry.allNameTokens.any((w) => w.startsWith(t)) ||
            entry.allCompactNames.any((c) => c.startsWith(t)))) {
      return const _TokenEval(_MatchLayer.lexical, 86);
    }

    // 3. Search terms (curated synonyms/aliases shipped in catalog).
    if (entry.allSearchTermTokens.contains(t)) {
      return const _TokenEval(_MatchLayer.lexical, 84);
    }
    if (!plan.isShortAcronym &&
        (entry.allSearchTermTokens.any((w) => w.startsWith(t)) ||
            entry.allCompactSearchTerms.any((c) => c.startsWith(t)))) {
      return const _TokenEval(_MatchLayer.lexical, 80);
    }

    // 4. Interior substring match (guarded: length >= 3 and never short acronyms).
    if (t.length >= 3 && !plan.isShortAcronym) {
      if (prefName.contains(t) || prefCompact.contains(t)) {
        return const _TokenEval(_MatchLayer.lexical, 78);
      }
      if (entry.allNormalizedNames.any((n) => n.contains(t)) ||
          entry.allCompactNames.any((c) => c.contains(t)) ||
          entry.allNormalizedSearchTerms.any((s) => s.contains(t))) {
        return const _TokenEval(_MatchLayer.lexical, 75);
      }
    }

    // 5. Exercise name synonyms (multilingual).
    for (final syn in plan.synonymPhrases) {
      if (_matchesSynonymPhrase(entry, syn)) {
        return const _TokenEval(_MatchLayer.lexical, 72);
      }
    }

    // 6. Semantic primary: category / primary muscles.
    if (_matchesMuscleGroups(
          plan.muscleGroups,
          t,
          entry.normalizedCategory,
          entry.primaryMuscleGroups,
          entry.primaryMuscleIds,
          entry.primaryMuscleTerms,
        )) {
      return const _TokenEval(_MatchLayer.semanticPrimary, 66);
    }

    // 7. Semantic primary: force vector (`push`/`pull`/`static`) or movement pattern.
    if (entry.forceVector != null &&
        plan.forceVectors.contains(entry.forceVector)) {
      return const _TokenEval(_MatchLayer.semanticPrimary, 62);
    }
    if (entry.movementPattern != null) {
      if (plan.movementPatterns.contains(entry.movementPattern)) {
        return const _TokenEval(_MatchLayer.semanticPrimary, 62);
      }
      final patternTokens = ExerciseSearchNormalization.tokenize(
        entry.movementPattern!,
      );
      if (patternTokens.contains(t)) {
        return const _TokenEval(_MatchLayer.semanticPrimary, 60);
      }
    }

    // 8. Semantic primary: equipment (primary or setup + translated names).
    if (plan.equipmentIds.isNotEmpty) {
      if (entry.primaryEquipmentIds.any(plan.equipmentIds.contains)) {
        return const _TokenEval(_MatchLayer.semanticPrimary, 60);
      }
      if (entry.allEquipmentIds.any(plan.equipmentIds.contains)) {
        return const _TokenEval(_MatchLayer.semanticPrimary, 58);
      }
    }
    if (entry.equipmentTerms.contains(t) ||
        (t.length >= 4 && entry.equipmentTerms.any((e) => e.startsWith(t)))) {
      return const _TokenEval(_MatchLayer.semanticPrimary, 58);
    }

    // 9. Semantic primary: classification axes, modality & usage tags.
    if ((entry.mechanic != null && plan.mechanics.contains(entry.mechanic)) ||
        (entry.laterality != null &&
            plan.lateralities.contains(entry.laterality)) ||
        (entry.difficulty != null &&
            plan.difficulties.contains(entry.difficulty)) ||
        (entry.modality != null && plan.modalities.contains(entry.modality)) ||
        entry.usageTags.any(plan.usageTags.contains) ||
        entry.usageTags.contains(t)) {
      return const _TokenEval(_MatchLayer.semanticPrimary, 55);
    }

    // 10. Semantic secondary: secondary muscles.
    if (_matchesMuscleGroups(
      plan.muscleGroups,
      t,
      '',
      entry.secondaryMuscleGroups,
      entry.secondaryMuscleIds,
      entry.secondaryMuscleTerms,
    )) {
      return const _TokenEval(_MatchLayer.semanticSecondary, 45);
    }

    // 11. Bounded fuzzy typo tolerance (length >= 4 only).
    if (t.length >= 4) {
      final maxDist = t.length <= 6 ? 1 : 2;
      var bestDist = maxDist + 1;

      for (final word in entry.allNameTokens) {
        if ((word.length - t.length).abs() > maxDist) continue;
        final d = ExerciseSearchNormalization.damerauLevenshtein(
          t,
          word,
          maxDistance: maxDist,
        );
        if (d < bestDist) bestDist = d;
        if (bestDist == 1) break;
      }
      if (bestDist > 1) {
        for (final word in entry.allSearchTermTokens) {
          if ((word.length - t.length).abs() > maxDist) continue;
          final d = ExerciseSearchNormalization.damerauLevenshtein(
            t,
            word,
            maxDistance: maxDist,
          );
          if (d < bestDist) bestDist = d;
          if (bestDist == 1) break;
        }
      }
      if (bestDist <= maxDist) {
        return _TokenEval(_MatchLayer.fuzzy, 35 - bestDist * 4);
      }

      // Fuzzy match against semantic concept keywords (e.g. `brsut` -> `brust`).
      for (final fuzzyConcept in plan.fuzzyConceptKeys) {
        if (_matchesConceptKey(entry, fuzzyConcept.key)) {
          return _TokenEval(
            _MatchLayer.fuzzy,
            28 - fuzzyConcept.distance * 4,
          );
        }
      }
    }

    return null;
  }

  static bool _matchesSynonymPhrase(ExerciseSearchEntry entry, String phrase) {
    final normPhrase = ExerciseSearchNormalization.normalize(phrase);
    if (normPhrase.isEmpty) return false;
    final compPhrase = ExerciseSearchNormalization.compact(phrase);
    final isShort = ExerciseSearchConcepts.shortAcronyms.contains(normPhrase);

    if (isShort) {
      return entry.allNameTokens.contains(normPhrase) ||
          entry.allSearchTermTokens.contains(normPhrase);
    }

    if (entry.allNormalizedNames.any((n) => n.contains(normPhrase)) ||
        entry.allCompactNames.any((c) => c.contains(compPhrase)) ||
        entry.allNormalizedSearchTerms.any((s) => s.contains(normPhrase))) {
      return true;
    }

    final phraseTokens = ExerciseSearchNormalization.tokenize(normPhrase);
    if (phraseTokens.length > 1) {
      return phraseTokens.every(
        (pt) =>
            entry.allNameTokens.contains(pt) ||
            entry.allSearchTermTokens.contains(pt),
      );
    }
    return false;
  }

  static bool _matchesMuscleGroups(
    Set<String> targetGroups,
    String token,
    String normalizedCategory,
    Set<String> entryGroups,
    List<String> entryMuscleIds,
    Set<String> entryMuscleTerms,
  ) {
    if (targetGroups.isNotEmpty) {
      if (normalizedCategory.isNotEmpty &&
          targetGroups.contains(normalizedCategory)) {
        return true;
      }
      if (entryGroups.any(targetGroups.contains)) {
        return true;
      }
    }
    if (normalizedCategory == token || entryGroups.contains(token)) {
      return true;
    }
    if (entryMuscleIds.contains(token) || entryMuscleTerms.contains(token)) {
      return true;
    }
    if (token.length >= 4 &&
        entryMuscleTerms.any((term) => term.startsWith(token))) {
      return true;
    }
    return false;
  }

  static bool _matchesConceptKey(ExerciseSearchEntry entry, String key) {
    final muscles = ExerciseSearchConcepts.muscleGroupsByTerm[key];
    if (muscles != null &&
        (muscles.contains(entry.normalizedCategory) ||
            entry.primaryMuscleGroups.any(muscles.contains))) {
      return true;
    }
    final forces = ExerciseSearchConcepts.forceVectorsByTerm[key];
    if (forces != null &&
        entry.forceVector != null &&
        forces.contains(entry.forceVector)) {
      return true;
    }
    final patterns = ExerciseSearchConcepts.movementPatternsByTerm[key];
    if (patterns != null &&
        entry.movementPattern != null &&
        patterns.contains(entry.movementPattern)) {
      return true;
    }
    final eq = ExerciseSearchConcepts.equipmentByTerm[key];
    if (eq != null && entry.allEquipmentIds.any(eq.contains)) {
      return true;
    }
    final mech = ExerciseSearchConcepts.mechanicsByTerm[key];
    if (mech != null &&
        entry.mechanic != null &&
        mech.contains(entry.mechanic)) {
      return true;
    }
    final lat = ExerciseSearchConcepts.lateralitiesByTerm[key];
    if (lat != null &&
        entry.laterality != null &&
        lat.contains(entry.laterality)) {
      return true;
    }
    final diff = ExerciseSearchConcepts.difficultiesByTerm[key];
    if (diff != null &&
        entry.difficulty != null &&
        diff.contains(entry.difficulty)) {
      return true;
    }
    final tags = ExerciseSearchConcepts.usageTagsByTerm[key];
    if (tags != null && entry.usageTags.any(tags.contains)) {
      return true;
    }
    final mod = ExerciseSearchConcepts.modalitiesByTerm[key];
    if (mod != null && entry.modality != null && mod.contains(entry.modality)) {
      return true;
    }
    return false;
  }
}
