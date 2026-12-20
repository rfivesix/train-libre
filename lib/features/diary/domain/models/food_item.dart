// lib/models/food_item.dart
import 'dart:convert';

import 'package:flutter/widgets.dart'; // Added for BuildContext

import '../../../../core/infrastructure/caffeine_catalog_resolver.dart';

enum FoodItemSource {
  off, // Open Food Facts
  base, // Base foods DB
  user, // Created by the user (default)
}

/// Represents a food item in the system.
///
/// Contains nutritional information, branding, and localized names.
class FoodItem {
  /// Unique database UUID. Nullable.
  final String? id;

  /// The barcode of the food item.
  final String barcode;

  /// The generic name of the food item.
  final String name; // Keep as fallback

  /// The name of the food item in German.
  final String nameDe; // New

  /// The name of the food item in English.
  final String nameEn; // New

  /// The name of the food item in French.
  final String nameFr;

  /// The name of the food item in Italian.
  final String nameIt;

  /// The name of the food item in Japanese.
  final String nameJa;

  /// The name of the food item in Spanish.
  final String nameEs;

  /// The name of the food item in Dutch.
  final String nameNl;

  /// The name of the food item in Swedish.
  final String nameSv;

  /// The brand or manufacturer of the food item.
  final String brand;

  /// Calories per 100g or 100ml.
  final int calories; // pro 100g

  /// Protein in grams per 100g or 100ml.
  final double protein; // pro 100g

  /// Carbohydrates in grams per 100g or 100ml.
  final double carbs; // pro 100g

  /// Fat in grams per 100g or 100ml.
  final double fat; // pro 100g

  /// The source of the food item data (e.g., Open Food Facts, Internal DB).
  final FoodItemSource source;

  /// The category or group the food belongs to.
  final String? category;

  /// Energy in kilojoules per 100g or 100ml.
  final double? kj;

  /// Fiber in grams per 100g or 100ml.
  final double? fiber;

  /// Sugar in grams per 100g or 100ml.
  final double? sugar;

  /// Salt in grams per 100g or 100ml.
  final double? salt;

  /// Sodium in grams per 100g or 100ml.
  final double? sodium;

  /// Calcium in milligrams per 100g or 100ml.
  final double? calcium;

  /// Whether the food item is a liquid (volume-based) instead of solid (weight-based).
  final bool? isLiquid;

  /// Whether the product is inherently a fluid/beverage.
  final bool isFluid;

  /// Caffeine content in milligrams per 100ml.
  final double? caffeineMgPer100ml;

  /// Caffeine content in milligrams per 100g.
  final double? caffeineMgPer100g;

  /// Full ingredients text.
  final String? ingredientsText;

  /// Analysis tags like 'vegan', 'vegetarian'.
  final List<String>? ingredientsAnalysisTags;

  /// List of additives (tags).
  final List<String>? additivesTags;

  /// Net quantity of the product.
  final double? productQuantity;

  /// Unit of the quantity (e.g., 'g', 'ml').
  final String? productQuantityUnit;

  /// Alias that retrieved this candidate, with its catalog language and scope.
  /// This is search evidence only; canonical display names remain unchanged.
  final String? catalogMatchAlias;
  final String? catalogMatchLanguage;
  final String? catalogMatchScope;
  final String? catalogMatchReviewStatus;

  /// Dynamic getter to determine if the food item is user-created/custom.
  bool get isCustom => source == FoodItemSource.user;

  /// Whether this item represents a beverage/liquid.
  bool get isFluidOrLiquid => isFluid || (isLiquid ?? false);

  /// Effective caffeine content in mg per 100ml (or 100g if specified per 100g).
  double? get effectiveCaffeinePer100ml {
    if (caffeineMgPer100ml != null && caffeineMgPer100ml! > 0) {
      return caffeineMgPer100ml;
    }
    if (caffeineMgPer100g != null && caffeineMgPer100g! > 0) {
      return caffeineMgPer100g;
    }
    final fallback = CaffeineCatalogResolver.lookupCaffeine(
      barcode,
      nameDe.isNotEmpty ? nameDe : name,
    );
    if (fallback != null && fallback > 0) {
      return fallback;
    }
    return caffeineMgPer100ml ?? caffeineMgPer100g;
  }

  /// Effective caffeine content in mg per 100g (or 100ml).
  double? get effectiveCaffeinePer100g {
    if (caffeineMgPer100g != null && caffeineMgPer100g! > 0) {
      return caffeineMgPer100g;
    }
    if (caffeineMgPer100ml != null && caffeineMgPer100ml! > 0) {
      return caffeineMgPer100ml;
    }
    final fallback = CaffeineCatalogResolver.lookupCaffeine(
      barcode,
      nameDe.isNotEmpty ? nameDe : name,
    );
    if (fallback != null && fallback > 0) {
      return fallback;
    }
    return caffeineMgPer100g ?? caffeineMgPer100ml;
  }

  /// Creates a new [FoodItem] instance.
  FoodItem({
    this.id,
    required this.barcode,
    required this.name,
    this.nameDe = '', // New
    this.nameEn = '', // New
    this.nameFr = '',
    this.nameIt = '',
    this.nameJa = '',
    this.nameEs = '',
    this.nameNl = '',
    this.nameSv = '',
    this.brand = '',
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.source = FoodItemSource.user,
    this.category,
    this.kj,
    this.fiber,
    this.sugar,
    this.salt,
    this.sodium,
    this.calcium,
    this.isLiquid,
    this.isFluid = false,
    this.caffeineMgPer100ml,
    this.caffeineMgPer100g,
    this.ingredientsText,
    this.ingredientsAnalysisTags,
    this.additivesTags,
    this.productQuantity,
    this.productQuantityUnit,
    this.catalogMatchAlias,
    this.catalogMatchLanguage,
    this.catalogMatchScope,
    this.catalogMatchReviewStatus,
  });

  /// Returns the name of the food item localized to the user's language.
  ///
  /// If [languageCode] is provided it takes precedence over the app locale.
  /// Priority: the matching translated name, then English, then German, then [name].
  String getLocalizedName(BuildContext? context, {String? languageCode}) {
    final lang = _normalizeLanguageCode(
      languageCode ??
          (context != null
              ? Localizations.localeOf(context).languageCode
              : 'de'),
    );

    final localizedName = switch (lang) {
      'de' => nameDe,
      'en' => nameEn,
      'fr' => nameFr,
      'it' => nameIt,
      'ja' => nameJa,
      'es' => nameEs,
      'nl' => nameNl,
      'sv' => nameSv,
      _ => '',
    };

    if (localizedName.isNotEmpty) {
      return localizedName;
    }
    if (nameEn.isNotEmpty) return nameEn;
    if (nameDe.isNotEmpty) return nameDe;
    if (nameFr.isNotEmpty) return nameFr;
    if (nameIt.isNotEmpty) return nameIt;
    if (nameJa.isNotEmpty) return nameJa;
    if (nameEs.isNotEmpty) return nameEs;
    if (nameNl.isNotEmpty) return nameNl;
    if (nameSv.isNotEmpty) return nameSv;
    return name;
  }

  /// Creates a [FoodItem] instance from a Map, typically from a database row.
  ///
  /// The [source] must be explicitly provided.
  factory FoodItem.fromMap(
    Map<String, dynamic> map, {
    required FoodItemSource source,
  }) {
    final rawCaffeine100ml =
        _toDoubleOrNull(map['caffeine_mg_per_100ml']) ??
        _toDoubleOrNull(map['caffeine']);
    final rawCaffeine100g =
        _toDoubleOrNull(map['caffeine_mg_per_100g']) ??
        _toDoubleOrNull(map['caffeine_mg_per100g']);
    final parsedIsFluid = _readBool(map['is_fluid']) ?? false;
    final parsedIsLiquid = _readBool(map['is_liquid']);
    final isDrink = parsedIsFluid || (parsedIsLiquid ?? false);

    final resolvedFallback = CaffeineCatalogResolver.lookupCaffeine(
      map['barcode']?.toString(),
      (map['name_de'] ?? map['name'])?.toString(),
    );
    final finalCaffeine100ml =
        rawCaffeine100ml ??
        (isDrink ? rawCaffeine100g : null) ??
        rawCaffeine100g ??
        resolvedFallback;
    final finalCaffeine100g =
        rawCaffeine100g ?? rawCaffeine100ml ?? resolvedFallback;

    final item = FoodItem(
      id: map['id']?.toString(),
      barcode: map['barcode'] ?? '',
      // FIXED LOGIC: Read all name variants
      name: map['name'] ?? '',
      nameDe: map['name_de'] ?? map['name'] ?? '',
      nameEn: map['name_en'] ?? map['name'] ?? '',
      nameFr: map['name_fr'] ?? map['nameFr'] ?? map['name'] ?? '',
      nameIt: map['name_it'] ?? map['nameIt'] ?? map['name'] ?? '',
      nameJa: map['name_ja'] ?? map['nameJa'] ?? map['name'] ?? '',
      nameEs: map['name_es'] ?? map['nameEs'] ?? '',
      nameNl: map['name_nl'] ?? map['nameNl'] ?? '',
      nameSv: map['name_sv'] ?? map['nameSv'] ?? '',
      brand: map['brand'] ?? '',
      category: map['category'] as String?,
      calories: (map['calories_100g'] as num?)?.round() ?? 0,
      protein: (map['protein_100g'] as num?)?.toDouble() ?? 0.0,
      carbs: (map['carbs_100g'] as num?)?.toDouble() ?? 0.0,
      fat: (map['fat_100g'] as num?)?.toDouble() ?? 0.0,
      source: source,
      kj: (map['kj_100g'] as num?)?.toDouble(),
      fiber: (map['fiber_100g'] as num?)?.toDouble(),
      sugar: (map['sugar_100g'] as num?)?.toDouble(),
      salt: (map['salt_100g'] as num?)?.toDouble(),
      sodium: (map['sodium_100g'] as num?)?.toDouble(),
      calcium: (map['calcium_100g'] as num?)?.toDouble(),
      isLiquid: parsedIsLiquid,
      isFluid: parsedIsFluid,
      caffeineMgPer100ml: finalCaffeine100ml,
      // Robust naming: check both caffeine_mg_per_100g (Python/Asset) and caffeine_mg_per100g (Drift default)
      caffeineMgPer100g: finalCaffeine100g,
      ingredientsText: map['ingredients_text'],

      ingredientsAnalysisTags: parseTags(map['ingredients_analysis_tags']),
      additivesTags: parseTags(map['additives_tags']),
      productQuantity: _toDoubleOrNull(map['product_quantity']),
      productQuantityUnit: map['product_quantity_unit'],
      catalogMatchAlias: map['catalog_match_alias']?.toString(),
      catalogMatchLanguage: map['catalog_match_language']?.toString(),
      catalogMatchScope: map['catalog_match_scope']?.toString(),
      catalogMatchReviewStatus: map['catalog_match_review_status']?.toString(),
    );

    return item;
  }

  /// Converts the [FoodItem] instance to a Map for database storage.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'barcode': barcode,
      'name': name,
      'name_de': nameDe, // New
      'name_en': nameEn, // New
      'name_fr': nameFr,
      'name_it': nameIt,
      'name_ja': nameJa,
      'name_es': nameEs,
      'name_nl': nameNl,
      'name_sv': nameSv,
      'brand': brand,
      'category': category,
      'calories_100g': calories,
      'protein_100g': protein,
      'carbs_100g': carbs,
      'fat_100g': fat,
      'kj_100g': kj,
      'fiber_100g': fiber,
      'sugar_100g': sugar,
      'salt_100g': salt,
      'sodium_100g': sodium,
      'calcium_100g': calcium,
      'is_liquid': (isLiquid == null) ? null : (isLiquid! ? 1 : 0),
      'is_fluid': isFluid ? 1 : 0,
      'caffeine_mg_per_100ml': caffeineMgPer100ml,
      'caffeine_mg_per_100g': caffeineMgPer100g,
      'ingredients_text': ingredientsText,
      'ingredients_analysis_tags': _listToJson(ingredientsAnalysisTags),
      'additives_tags': _listToJson(additivesTags),
      'product_quantity': productQuantity,
      'product_quantity_unit': productQuantityUnit,
    };
  }

  static bool? _readBool(dynamic v) {
    if (v == null) return null;
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) {
      final s = v.toLowerCase().trim();
      return s == '1' || s == 'true' || s == 'yes';
    }
    return null;
  }

  static double? _toDoubleOrNull(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v.replaceAll(',', '.'));
    return null;
  }

  static List<String>? parseTags(dynamic v) {
    if (v == null) return null;
    if (v is List) return v.map((e) => e.toString()).toList();
    if (v is String) {
      if (v.startsWith('[') && v.endsWith(']')) {
        try {
          final decoded = jsonDecode(v);
          if (decoded is List) {
            return decoded.map((e) => e.toString()).toList();
          }
        } catch (_) {
          // Fallback: manual split for non-standard JSON (e.g. single-quoted)
          return v
              .substring(1, v.length - 1)
              .split(',')
              .map((e) => e.trim().replaceAll('"', '').replaceAll("'", ""))
              .where((e) => e.isNotEmpty)
              .toList();
        }
      }
      return [v];
    }
    return null;
  }

  static String? _listToJson(List<String>? list) {
    if (list == null) return null;
    return jsonEncode(list);
  }

  static String _normalizeLanguageCode(String code) {
    final cleaned = code.trim().toLowerCase().replaceAll('_', '-');
    return cleaned.split('-').first;
  }

  FoodItem copyWithNames({
    String? nameDe,
    String? nameEn,
    String? nameFr,
    String? nameIt,
    String? nameJa,
    String? nameEs,
    String? nameNl,
    String? nameSv,
  }) {
    return FoodItem(
      id: id,
      barcode: barcode,
      name: name,
      nameDe: nameDe ?? this.nameDe,
      nameEn: nameEn ?? this.nameEn,
      nameFr: nameFr ?? this.nameFr,
      nameIt: nameIt ?? this.nameIt,
      nameJa: nameJa ?? this.nameJa,
      nameEs: nameEs ?? this.nameEs,
      nameNl: nameNl ?? this.nameNl,
      nameSv: nameSv ?? this.nameSv,
      brand: brand,
      calories: calories,
      protein: protein,
      carbs: carbs,
      fat: fat,
      sugar: sugar,
      fiber: fiber,
      salt: salt,
      kj: kj,
      sodium: sodium,
      calcium: calcium,
      isLiquid: isLiquid,
      isFluid: isFluid,
      caffeineMgPer100ml: caffeineMgPer100ml,
      caffeineMgPer100g: caffeineMgPer100g,
      ingredientsText: ingredientsText,
      ingredientsAnalysisTags: ingredientsAnalysisTags,
      additivesTags: additivesTags,
      productQuantity: productQuantity,
      productQuantityUnit: productQuantityUnit,
      source: source,
      category: category,
    );
  }
}
