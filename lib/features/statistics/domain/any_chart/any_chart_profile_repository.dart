import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'any_chart_models.dart';

/// Persisted snapshot of all Any-Chart profiles and the currently selected ID.
class AnyChartProfileState {
  const AnyChartProfileState({
    required this.profiles,
    required this.activeProfileId,
  });

  final List<AnyChartProfile> profiles;
  final String activeProfileId;

  AnyChartProfile get activeProfile {
    for (final profile in profiles) {
      if (profile.id == activeProfileId) return profile;
    }
    return profiles.first;
  }
}

/// Manages local persistence and CRUD for Any-Chart comparison profiles.
///
/// Ships with three curated starter profiles out of the box and supports
/// creating (auto-named `Profile 1..N`), renaming, updating, and deleting
/// profiles while guaranteeing at least one active profile always exists.
class AnyChartProfileRepository {
  AnyChartProfileRepository({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  static const String _profilesKey = 'any_chart_profiles_v1';
  static const String _activeProfileIdKey = 'any_chart_active_profile_id_v1';

  /// Broadcasts profile/metric changes so the Statistics Hub preview card
  /// refreshes immediately without restarting or polling.
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  static void notifyChanged() {
    revision.value = revision.value + 1;
  }

  final Uuid _uuid;

  /// The three built-in starter comparison profiles shown on fresh installs.
  static List<AnyChartProfile> defaultProfiles() => const [
    AnyChartProfile(
      id: 'starter_recovery',
      name: 'Recovery',
      presetNameKey: 'recovery',
      primaryMetricId: 'sleep.score',
      secondaryMetricId: 'pulse.resting',
      viewMode: AnyChartViewMode.auto,
    ),
    AnyChartProfile(
      id: 'starter_body_nutrition',
      name: 'Body & Nutrition',
      presetNameKey: 'body_nutrition',
      primaryMetricId: 'body.weight_trend',
      secondaryMetricId: 'nutrition.protein',
      viewMode: AnyChartViewMode.auto,
    ),
    AnyChartProfile(
      id: 'starter_activity_sleep',
      name: 'Activity & Sleep',
      presetNameKey: 'activity_sleep',
      primaryMetricId: 'activity.steps',
      secondaryMetricId: 'sleep.duration',
      viewMode: AnyChartViewMode.auto,
    ),
  ];

  /// Computes the next unused automatic profile number (`1, 2, 3, 4, ...`).
  ///
  /// If existing profiles already use e.g. `Profile 1` and `Profile 2`, or
  /// there are 3 starter profiles, returns the next intuitive number that does
  /// not collide with any existing localized or custom name.
  static int nextAutoProfileNumber({
    required List<AnyChartProfile> existingProfiles,
    required String Function(AnyChartProfile) resolveDisplayName,
    required String Function(int number) formatAutoName,
  }) {
    final normalizedExisting = {
      for (final p in existingProfiles)
        resolveDisplayName(p).trim().toLowerCase(),
    };
    var candidate = 1;
    while (normalizedExisting.contains(
      formatAutoName(candidate).trim().toLowerCase(),
    )) {
      candidate++;
    }
    return candidate;
  }

  Future<AnyChartProfileState> load() async {
    final prefs = await SharedPreferences.getInstance();
    final rawJson = prefs.getString(_profilesKey);
    List<AnyChartProfile> profiles = const [];

    if (rawJson != null && rawJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawJson);
        if (decoded is List) {
          profiles = decoded
              .whereType<Map>()
              .map(
                (entry) => AnyChartProfile.fromJson(
                  Map<String, dynamic>.from(entry),
                ),
              )
              .whereType<AnyChartProfile>()
              .toList(growable: false);
        }
      } catch (_) {
        profiles = const [];
      }
    }

    if (profiles.isEmpty) {
      profiles = defaultProfiles();
      await _persist(prefs, profiles, profiles.first.id);
      return AnyChartProfileState(
        profiles: profiles,
        activeProfileId: profiles.first.id,
      );
    }

    final savedActiveId = prefs.getString(_activeProfileIdKey);
    final activeId = profiles.any((p) => p.id == savedActiveId)
        ? savedActiveId!
        : profiles.first.id;
    return AnyChartProfileState(
      profiles: List.unmodifiable(profiles),
      activeProfileId: activeId,
    );
  }

  Future<AnyChartProfileState> setActiveProfile(String profileId) async {
    final current = await load();
    final validId = current.profiles.any((p) => p.id == profileId)
        ? profileId
        : current.profiles.first.id;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeProfileIdKey, validId);
    notifyChanged();
    return AnyChartProfileState(
      profiles: current.profiles,
      activeProfileId: validId,
    );
  }

  Future<AnyChartProfileState> saveProfile(AnyChartProfile updated) async {
    final current = await load();
    final list = List<AnyChartProfile>.from(current.profiles);
    final index = list.indexWhere((p) => p.id == updated.id);
    if (index >= 0) {
      list[index] = updated;
    } else {
      list.add(updated);
    }
    final prefs = await SharedPreferences.getInstance();
    final activeId = list.any((p) => p.id == current.activeProfileId)
        ? current.activeProfileId
        : updated.id;
    await _persist(prefs, list, activeId);
    notifyChanged();
    return AnyChartProfileState(
      profiles: List.unmodifiable(list),
      activeProfileId: activeId,
    );
  }

  Future<AnyChartProfileState> createProfile({
    required String name,
    String primaryMetricId = 'sleep.score',
    String? secondaryMetricId = 'nutrition.protein',
    AnyChartViewMode viewMode = AnyChartViewMode.auto,
    bool activate = true,
  }) async {
    final current = await load();
    final trimmed = name.trim();
    final profile = AnyChartProfile(
      id: _uuid.v4(),
      name: trimmed.isEmpty ? 'Profile ${current.profiles.length + 1}' : trimmed,
      primaryMetricId: primaryMetricId,
      secondaryMetricId: secondaryMetricId,
      viewMode: viewMode,
    );
    final list = [...current.profiles, profile];
    final nextActiveId = activate ? profile.id : current.activeProfileId;
    final prefs = await SharedPreferences.getInstance();
    await _persist(prefs, list, nextActiveId);
    notifyChanged();
    return AnyChartProfileState(
      profiles: List.unmodifiable(list),
      activeProfileId: nextActiveId,
    );
  }

  Future<AnyChartProfileState> renameProfile({
    required String profileId,
    required String newName,
  }) async {
    final trimmed = newName.trim();
    final current = await load();
    if (trimmed.isEmpty) return current;
    final list = current.profiles
        .map(
          (p) => p.id == profileId
              ? p.copyWith(name: trimmed, clearPresetNameKey: true)
              : p,
        )
        .toList(growable: false);
    final prefs = await SharedPreferences.getInstance();
    await _persist(prefs, list, current.activeProfileId);
    notifyChanged();
    return AnyChartProfileState(
      profiles: List.unmodifiable(list),
      activeProfileId: current.activeProfileId,
    );
  }

  Future<AnyChartProfileState> deleteProfile(
    String profileId, {
    required String fallbackAutoName,
  }) async {
    final current = await load();
    final remaining = current.profiles
        .where((p) => p.id != profileId)
        .toList(growable: false);

    final List<AnyChartProfile> nextProfiles;
    if (remaining.isEmpty) {
      nextProfiles = [
        AnyChartProfile(
          id: _uuid.v4(),
          name: fallbackAutoName.trim().isEmpty
              ? 'Profile 1'
              : fallbackAutoName.trim(),
          primaryMetricId: 'sleep.score',
          secondaryMetricId: 'pulse.resting',
        ),
      ];
    } else {
      nextProfiles = remaining;
    }

    final nextActiveId = nextProfiles.any((p) => p.id == current.activeProfileId)
        ? current.activeProfileId
        : nextProfiles.first.id;

    final prefs = await SharedPreferences.getInstance();
    await _persist(prefs, nextProfiles, nextActiveId);
    notifyChanged();
    return AnyChartProfileState(
      profiles: List.unmodifiable(nextProfiles),
      activeProfileId: nextActiveId,
    );
  }

  Future<AnyChartProfileState> resetDefaults() async {
    final defaults = defaultProfiles();
    final prefs = await SharedPreferences.getInstance();
    await _persist(prefs, defaults, defaults.first.id);
    notifyChanged();
    return AnyChartProfileState(
      profiles: List.unmodifiable(defaults),
      activeProfileId: defaults.first.id,
    );
  }

  Future<void> _persist(
    SharedPreferences prefs,
    List<AnyChartProfile> profiles,
    String activeProfileId,
  ) async {
    final encoded = jsonEncode([for (final p in profiles) p.toJson()]);
    await prefs.setString(_profilesKey, encoded);
    await prefs.setString(_activeProfileIdKey, activeProfileId);
  }
}
