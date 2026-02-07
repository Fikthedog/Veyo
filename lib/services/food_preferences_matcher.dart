/// Models a preference conflict warning when analyzing a product.
class PreferenceWarning {
  final String preference; // e.g., "Vegan", "Halal"
  final String message; // e.g., "This food might not be vegan based on your preferences."
  final double confidence; // 0.0 to 1.0, how certain is the match

  PreferenceWarning({required this.preference, required this.message, this.confidence = 1.0});
}

/// Service that analyzes products against user food preferences and returns warnings.
class FoodPreferencesMatcher {
  // Known animal-derived or non-vegan additives by E-number
  static const Map<String, String> _nonVeganAdditives = {
    'e120': 'cochineal (insect-derived)',
    'e904': 'shellac (insect-derived)',
    'e542': 'edible bone phosphate (animal-derived)',
  };

  // Alcohol-derived additives or with alcohol content (relevant for halal)
  static const Map<String, String> _alcoholAdditives = {
    'e414': 'acacia gum (may contain alcohol in processing)',
    'e422': 'glycerol (may be alcohol-derived)',
  };

  // Additives with questionable origin for kosher (shellac, carmine, etc.)
  static const Map<String, String> _nonKosherAdditives = {
    'e120': 'cochineal (insect-derived, not kosher)',
    'e904': 'shellac (insect-derived, not kosher)',
  };

  // Known gluten-containing ingredients
  static const List<String> _glutenIngredients = [
    'wheat',
    'barley',
    'rye',
    'spelt',
    'kamut',
    'einkorn',
    'emmer',
    'oat',
  ];

  /// Analyzes a product against user preferences and returns any warnings.
  /// 
  /// Takes:
  /// - Product data (name, ingredients, additives, tags, etc.)
  /// - User preferences list (e.g., ["Vegan", "Gluten-Free"])
  /// 
  /// Returns a list of [PreferenceWarning] objects.
  static List<PreferenceWarning> analyzeProduct({
    required Map<String, dynamic> product,
    required List<String> preferences,
  }) {
    final warnings = <PreferenceWarning>[];

    if (preferences.isEmpty) return warnings;

    // Extract ingredients and additives from product
    final ingredients = _extractIngredients(product);
    final additives = _extractAdditives(product);
    final tags = _extractTags(product);
    final categories = _extractCategories(product);

    for (final pref in preferences) {
      final prefLower = pref.toLowerCase();

      if (prefLower == 'vegan') {
        _checkVegan(warnings, ingredients, additives);
      } else if (prefLower == 'vegetarian') {
        _checkVegetarian(warnings, ingredients, additives);
      } else if (prefLower == 'halal') {
        _checkHalal(warnings, ingredients, additives);
      } else if (prefLower == 'kosher') {
        _checkKosher(warnings, ingredients, additives);
      } else if (prefLower == 'gluten-free') {
        _checkGlutenFree(warnings, ingredients, categories, additives);
      } else if (prefLower == 'organic') {
        _checkOrganic(warnings, tags, categories);
      }
    }

    return warnings;
  }

  static void _checkVegan(
    List<PreferenceWarning> warnings,
    List<String> ingredients,
    List<String> additives,
  ) {
    // Check for obvious non-vegan ingredients
    final nonVeganIng = [
      'milk',
      'dairy',
      'lactose',
      'honey',
      'egg',
      'fish',
      'meat',
      'chicken',
      'beef',
      'pork',
      'gelatin',
      'gelatine',
      'carmine',
      'cochineal',
      'shellac',
      'beeswax',
      'lanolin',
    ];

    for (final ing in ingredients) {
      final ingLower = ing.toLowerCase();
      for (final nonVegan in nonVeganIng) {
        if (ingLower.contains(nonVegan)) {
          warnings.add(PreferenceWarning(
            preference: 'Vegan',
            message: 'This food might not be vegan (contains $ing).',
            confidence: 0.95,
          ));
          return;
        }
      }
    }

    // Check additives
    for (final additive in additives) {
      final addLower = additive.toLowerCase().replaceAll(RegExp(r'[^0-9a-z]'), '');
      if (_nonVeganAdditives.keys.any((k) => k.replaceAll(RegExp(r'[^0-9a-z]'), '') == addLower)) {
        warnings.add(PreferenceWarning(
          preference: 'Vegan',
          message: 'This food might not be vegan (contains additive $additive).',
          confidence: 0.9,
        ));
        return;
      }
    }
  }

  static void _checkVegetarian(
    List<PreferenceWarning> warnings,
    List<String> ingredients,
    List<String> additives,
  ) {
    // Check for meat/fish but allow dairy/eggs
    final nonVegIng = [
      'meat',
      'chicken',
      'beef',
      'pork',
      'fish',
      'shellfish',
      'anchovy',
      'rennet',
    ];

    for (final ing in ingredients) {
      final ingLower = ing.toLowerCase();
      for (final nonVeg in nonVegIng) {
        if (ingLower.contains(nonVeg)) {
          warnings.add(PreferenceWarning(
            preference: 'Vegetarian',
            message: 'This food might not be vegetarian (contains $ing).',
            confidence: 0.95,
          ));
          return;
        }
      }
    }

    // Check for shellac
    final shellac = additives.any((a) => a.toLowerCase().contains('904') || a.toLowerCase().contains('shellac'));
    if (shellac) {
      warnings.add(PreferenceWarning(
        preference: 'Vegetarian',
        message: 'This food might not be vegetarian (contains shellac additive).',
        confidence: 0.85,
      ));
    }
  }

  static void _checkHalal(
    List<PreferenceWarning> warnings,
    List<String> ingredients,
    List<String> additives,
  ) {
    // Check for pork and non-halal meat
    final nonHalalIng = [
      'pork',
      'beef',
      'chicken',
      'fish',
      'alcohol',
      'wine',
      'brandy',
    ];

    for (final ing in ingredients) {
      final ingLower = ing.toLowerCase();
      for (final nonHalal in nonHalalIng) {
        if (ingLower.contains(nonHalal)) {
          warnings.add(PreferenceWarning(
            preference: 'Halal',
            message: 'This food might not be halal (contains $ing).',
            confidence: 0.8,
          ));
          return;
        }
      }
    }

    // Check for alcohol-derived additives
    for (final additive in additives) {
      final addLower = additive.toLowerCase().replaceAll(RegExp(r'[^0-9a-z]'), '');
      if (_alcoholAdditives.keys.any((k) => k.replaceAll(RegExp(r'[^0-9a-z]'), '') == addLower)) {
        warnings.add(PreferenceWarning(
          preference: 'Halal',
          message: 'This food might contain alcohol-derived additives.',
          confidence: 0.7, // Lower confidence as alcohol processing may not affect halal status
        ));
        return;
      }
    }
  }

  static void _checkKosher(
    List<PreferenceWarning> warnings,
    List<String> ingredients,
    List<String> additives,
  ) {
    // Simplified: check for shellfish, shellac, and other non-kosher items
    final nonKosherIng = [
      'shellfish',
      'pork',
      'alcohol',
      'wine',
    ];

    for (final ing in ingredients) {
      final ingLower = ing.toLowerCase();
      for (final nonKosher in nonKosherIng) {
        if (ingLower.contains(nonKosher)) {
          warnings.add(PreferenceWarning(
            preference: 'Kosher',
            message: 'This food might not be kosher (contains $ing).',
            confidence: 0.85,
          ));
          return;
        }
      }
    }

    // Check additives like cochineal and shellac
    for (final additive in additives) {
      final addLower = additive.toLowerCase().replaceAll(RegExp(r'[^0-9a-z]'), '');
      if (_nonKosherAdditives.keys.any((k) => k.replaceAll(RegExp(r'[^0-9a-z]'), '') == addLower)) {
        warnings.add(PreferenceWarning(
          preference: 'Kosher',
          message: 'This food might not be kosher (unknown additive origin).',
          confidence: 0.75,
        ));
        return;
      }
    }
  }

  static void _checkGlutenFree(
    List<PreferenceWarning> warnings,
    List<String> ingredients,
    List<String> categories,
    List<String> additives,
  ) {
    // Check ingredients for gluten-containing items
    for (final ing in ingredients) {
      final ingLower = ing.toLowerCase();
      for (final gluten in _glutenIngredients) {
        if (ingLower.contains(gluten)) {
          warnings.add(PreferenceWarning(
            preference: 'Gluten-Free',
            message: 'This food might not be gluten-free (contains $ing).',
            confidence: 0.95,
          ));
          return;
        }
      }
    }

    // Check categories
    for (final cat in categories) {
      final catLower = cat.toLowerCase();
      if (catLower.contains('pasta') || catLower.contains('bread') || catLower.contains('cereal')) {
        warnings.add(PreferenceWarning(
          preference: 'Gluten-Free',
          message: 'This food might not be gluten-free (category suggests gluten content).',
          confidence: 0.75,
        ));
        return;
      }
    }

    // Check modified starch additives (may contain gluten)
    for (final additive in additives) {
      final addLower = additive.toLowerCase();
      if (addLower.contains('14') && addLower.contains('starch')) {
        warnings.add(PreferenceWarning(
          preference: 'Gluten-Free',
          message: 'This food might contain gluten (modified starch may not be gluten-free).',
          confidence: 0.6,
        ));
        return;
      }
    }
  }

  static void _checkOrganic(
    List<PreferenceWarning> warnings,
    List<String> tags,
    List<String> categories,
  ) {
    // Check if the product has an organic certification label
    final hasOrganic = tags.any((t) => t.toLowerCase().contains('organic'));
    if (!hasOrganic) {
      warnings.add(PreferenceWarning(
        preference: 'Organic',
        message: 'This food might not be organic (no organic certification found).',
        confidence: 0.5, // Lower confidence as absence doesn't mean non-organic
      ));
    }
  }

  // Helper: Extract ingredients from product
  static List<String> _extractIngredients(Map<String, dynamic> product) {
    final ingredientStr = product['ingredients_text'] ?? product['ingredients'];
    if (ingredientStr is String) {
      return ingredientStr.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    }
    final ingredientsList = product['ingredients'];
    if (ingredientsList is List) {
      return ingredientsList.whereType<String>().toList();
    }
    return [];
  }

  // Helper: Extract additives from product
  static List<String> _extractAdditives(Map<String, dynamic> product) {
    final tags = product['additives_tags'];
    if (tags is List) {
      return tags.whereType<String>().toList();
    }
    final addStr = product['additives'];
    if (addStr is String) {
      return addStr.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    }
    return [];
  }

  // Helper: Extract tags from product
  static List<String> _extractTags(Map<String, dynamic> product) {
    final tags = product['tags'];
    if (tags is List) {
      return tags.whereType<String>().toList();
    }
    final tagsStr = product['tags_all'];
    if (tagsStr is List) {
      return tagsStr.whereType<String>().toList();
    }
    return [];
  }

  // Helper: Extract categories from product
  static List<String> _extractCategories(Map<String, dynamic> product) {
    final cats = product['categories'];
    if (cats is String) {
      return cats.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    }
    final catsList = product['categories_tags'];
    if (catsList is List) {
      return catsList.whereType<String>().toList();
    }
    return [];
  }
}
