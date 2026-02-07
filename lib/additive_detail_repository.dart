import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:yuka_clone/additive_overrides.dart';

class AdditiveDetail {
  final String code;
  final String? nameEn;
  final String? category;
  final String? descriptionEn;
  final String? riskLevel;
  final int? rating;
  final bool? isVegan;
  final bool? isVegetarian;
  final String? wikidata;

  AdditiveDetail({
    required this.code,
    this.nameEn,
    this.category,
    this.descriptionEn,
    this.riskLevel,
    this.rating,
    this.isVegan,
    this.isVegetarian,
    this.wikidata,
  });

  factory AdditiveDetail.fromJson(String code, Map<String, dynamic> json) {
    final name = json['name'];
    final nameEn = name is Map ? name['en'] : name?.toString();

    final description = json['description'];
    final descriptionEn = description is Map ? description['en'] : description?.toString();

    return AdditiveDetail(
      code: code,
      nameEn: nameEn?.toString(),
      category: json['category']?.toString(),
      descriptionEn: descriptionEn?.toString(),
      riskLevel: json['risk_level']?.toString() ?? json['risks']?.toString(),
      rating: json['rating'] is int ? json['rating'] as int : (json['rating'] is num ? (json['rating'] as num).toInt() : null),
      isVegan: json['is_vegan'] is bool ? json['is_vegan'] : null,
      isVegetarian: json['is_vegetarian'] is bool ? json['is_vegetarian'] : null,
      wikidata: json['wikidata']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'code': code,
    'nameEn': nameEn,
    'category': category,
    'descriptionEn': descriptionEn,
    'riskLevel': riskLevel,
    'rating': rating,
    'isVegan': isVegan,
    'isVegetarian': isVegetarian,
    'wikidata': wikidata,
  };
}

class AdditiveDetailRepository {
  late Box<Map> _cache;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    try {
      _cache = await Hive.openBox<Map>('additive_details');
      _initialized = true;
    } catch (_) {
      // If box is already open, get reference
      _cache = Hive.box<Map>('additive_details');
      _initialized = true;
    }
  }

  String _cacheKey(String code) => 'additive_${code.toLowerCase()}';

  /// Get additive detail by code. Will prefer `additiveOverrides` entries
  /// matched by several normalized key variants or by display name. This
  /// method guarantees a non-null AdditiveDetail (final fallback provides
  /// a minimal object) so UI never shows an empty screen.
  Future<AdditiveDetail> getAdditiveDetail(String code, {String? displayName}) async {
    await init();

    // Normalise code forms for lookup - generate multiple candidates
    final codeLower = code.toLowerCase();
    final codeNoPrefix = codeLower.replaceAll(RegExp(r'^(en[_:])?'), '').toLowerCase();
    final codeDigitsOnly = codeNoPrefix.replaceAll(RegExp(r'[^0-9a-z]'), '');
    // Canonical form without leading 'en' or 'e' for fuzzy matching (e.g. '160c')
    String canonicalCode = codeDigitsOnly;
    if (canonicalCode.startsWith('en')) canonicalCode = canonicalCode.substring(2);
    if (canonicalCode.startsWith('e')) canonicalCode = canonicalCode.substring(1);
    
    // Generate all candidate key variants
    final candidates = <String>{
      codeLower,
      codeNoPrefix,
      codeLower.replaceAll(':', '_'),
      codeNoPrefix.replaceAll(':', '_'),
      'en:$codeNoPrefix',
      'en_$codeNoPrefix',
      codeLower.replaceAll('_', ':'),
      codeDigitsOnly,
      'en:$codeDigitsOnly',
      'e_$codeDigitsOnly',
    }.toList();

    // Check local overrides first with exact match
    for (final c in candidates) {
      if (additiveOverrides.containsKey(c)) {
        final map = additiveOverrides[c]!;
        return AdditiveDetail(
          code: code,
          nameEn: map['name']?.toString(),
          category: map['category']?.toString(),
          descriptionEn: map['description']?.toString(),
          riskLevel: map['risks']?.toString(),
          rating: map['rating'] is int ? map['rating'] as int : (map['rating'] is num ? (map['rating'] as num).toInt() : null),
          isVegan: map['isVegan'] is bool ? map['isVegan'] as bool : null,
          isVegetarian: map['isVegetarian'] is bool ? map['isVegetarian'] as bool : null,
          wikidata: map['wikidata']?.toString(),
        );
      }
    }

    // Fuzzy match by canonical numeric code
    for (final key in additiveOverrides.keys) {
      var keyNorm = key.toLowerCase().replaceAll(RegExp(r'[^0-9a-z]'), '');
      if (keyNorm.startsWith('en')) keyNorm = keyNorm.substring(2);
      if (keyNorm.startsWith('e')) keyNorm = keyNorm.substring(1);
      if (keyNorm == canonicalCode && canonicalCode.isNotEmpty) {
        final map = additiveOverrides[key]!;
        return AdditiveDetail(
          code: code,
          nameEn: map['name']?.toString(),
          category: map['category']?.toString(),
          descriptionEn: map['description']?.toString(),
          riskLevel: map['risks']?.toString(),
          rating: map['rating'] is int ? map['rating'] as int : (map['rating'] is num ? (map['rating'] as num).toInt() : null),
          isVegan: map['isVegan'] is bool ? map['isVegan'] as bool : null,
          isVegetarian: map['isVegetarian'] is bool ? map['isVegetarian'] as bool : null,
          wikidata: map['wikidata']?.toString(),
        );
      }
    }

    // Match by normalized display name when provided (handles inputs like "Sulphite ammonia caramel")
    if (displayName != null && displayName.trim().isNotEmpty) {
      final inputNorm = displayName.toLowerCase().replaceAll(RegExp(r'[^0-9a-z]'), '');
      for (final key in additiveOverrides.keys) {
        final map = additiveOverrides[key]!;
        final name = map['name']?.toString().toLowerCase() ?? '';
        final nameNorm = name.replaceAll(RegExp(r'[^0-9a-z]'), '');
        if (nameNorm == inputNorm) {
          return AdditiveDetail(
            code: code,
            nameEn: map['name']?.toString(),
            category: map['category']?.toString(),
            descriptionEn: map['description']?.toString(),
            riskLevel: map['risks']?.toString(),
            rating: map['rating'] is int ? map['rating'] as int : (map['rating'] is num ? (map['rating'] as num).toInt() : null),
            isVegan: map['isVegan'] is bool ? map['isVegan'] as bool : null,
            isVegetarian: map['isVegetarian'] is bool ? map['isVegetarian'] as bool : null,
            wikidata: map['wikidata']?.toString(),
          );
        }
      }
    }

    // Try cache first
    final cacheKey = _cacheKey(code);
    try {
      final cached = _cache.get(cacheKey);
      if (cached != null) {
        final detail = AdditiveDetail.fromJson(code, Map<String, dynamic>.from(cached));
        return detail;
      }
    } catch (_) {}

    // Try API (best-effort). Network data is only used if overrides did not match.
    try {
      final uri = Uri.parse('https://world.openfoodfacts.org/additive/en:$code.json');
      final resp = await http.get(uri).timeout(const Duration(seconds: 10));
      if (resp.statusCode == 200) {
        final json = jsonDecode(resp.body) as Map<String, dynamic>;
        final detail = AdditiveDetail.fromJson(code, json);

        // Cache it
        try {
          await _cache.put(cacheKey, json);
        } catch (_) {}

        return detail;
      }
    } catch (_) {}

    // FINAL FALLBACK: always return a minimal AdditiveDetail so UI never shows blank.
    return AdditiveDetail(
      code: code,
      nameEn: displayName?.trim().isNotEmpty == true ? displayName : code,
      descriptionEn: null,
      riskLevel: null,
      rating: null,
    );
  }
}
