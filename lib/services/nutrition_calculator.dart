/// Utility for extracting and calculating nutrition based on product weight and portion.
class NutritionCalculator {
  /// Extracts serving information from Open Food Facts product data.
  /// Returns (servingQuantity, servingQuantityUnit, servingSize).
  /// Returns (null, null, null) if no serving data available.
  static (double?, String?, String?) extractServingInfo(
    Map<String, dynamic> product,
  ) {
    final servingQuantity = product['serving_quantity'];
    final servingQuantityUnit = product['serving_quantity_unit'];
    final servingSize = product['serving_size'] ?? product['serving_size_imported'];

    double? qty = servingQuantity is num
        ? servingQuantity.toDouble()
        : (servingQuantity is String ? double.tryParse(servingQuantity) : null);

    return (qty, servingQuantityUnit?.toString(), servingSize?.toString());
  }

  /// Converts per-100g nutrition values to per-serving using serving_quantity.
  /// 
  /// Formula: perServingValue = (per100gValue / 100) * serving_quantity
  /// 
  /// Returns null if serving_quantity is not available.
  static Map<String, double>? convertMacrosToPerServing(
    Map<String, double> macrosPer100g,
    double? servingQuantity,
  ) {
    if (servingQuantity == null || servingQuantity <= 0) return null;

    final servingFactor = servingQuantity / 100;
    return macrosPer100g.map((key, value) => MapEntry(key, value * servingFactor));
  }

  /// Converts calories per 100g to per-serving.
  static double? convertCaloriesToPerServing(
    double caloriesPer100g,
    double? servingQuantity,
  ) {
    if (servingQuantity == null || servingQuantity <= 0) return null;
    if (caloriesPer100g <= 0) return null;

    final servingFactor = servingQuantity / 100;
    return caloriesPer100g * servingFactor;
  }

  /// Formats serving description: "1 serving (100 g)" or custom serving_size text.
  static String formatServingDescription(
    double? servingQuantity,
    String? servingQuantityUnit,
    String? servingSize,
  ) {
    if (servingSize != null && servingSize.isNotEmpty) {
      return servingSize; // Use human-readable serving_size if available
    }

    if (servingQuantity != null && servingQuantity > 0) {
      final unit = servingQuantityUnit ?? 'g';
      return '${servingQuantity.toStringAsFixed(0)} $unit';
    }

    return 'per serving';
  }
  /// 
  /// Tries to parse:
  /// - `quantity` field (e.g., "500 g", "330 ml", "1 bar (45 g)")
  /// - `product_quantity` field (e.g., "500")
  /// 
  /// Returns [grams, isEstimated]. Returns [0, true] if unable to extract.
  static (double grams, bool isEstimated) extractProductWeightGrams(
    Map<String, dynamic> product,
  ) {
    // Try quantity field (often has units)
    final quantityStr = product['quantity']?.toString().trim();
    if (quantityStr != null && quantityStr.isNotEmpty) {
      final result = _parseQuantityString(quantityStr);
      if (result > 0) return (result, false);
    }

    // Try product_quantity as fallback (usually in grams)
    final productQty = product['product_quantity'];
    if (productQty is num) {
      return (productQty.toDouble(), false);
    }
    if (productQty is String) {
      final num = double.tryParse(productQty);
      if (num != null && num > 0) return (num, false);
    }

    // Unable to extract—fallback to 100g (estimated)
    return (100, true);
  }

  /// Tries to extract grams from strings like "500 g", "330 ml", "1 bar (45 g)", etc.
  static double _parseQuantityString(String qty) {
    final lower = qty.toLowerCase();

    // Try to find parenthetical grams: "(45 g)", "(200 ml)", etc.
    final parenMatch = RegExp(r'\(([0-9.]+)\s*(g|ml|l|kg)\)').firstMatch(lower);
    if (parenMatch != null) {
      final numStr = parenMatch.group(1);
      final unit = parenMatch.group(2);
      if (numStr != null && unit != null) {
        final num = double.tryParse(numStr) ?? 0;
        return _convertToGrams(num, unit);
      }
    }

    // Try pattern like "500 g" or "330 ml"
    final match = RegExp(r'([0-9.]+)\s*(g|ml|l|kg)').firstMatch(lower);
    if (match != null) {
      final numStr = match.group(1);
      final unit = match.group(2);
      if (numStr != null && unit != null) {
        final num = double.tryParse(numStr) ?? 0;
        return _convertToGrams(num, unit);
      }
    }

    // Try just a number (assume grams)
    final num = double.tryParse(qty);
    if (num != null && num > 0) return num;

    return 0;
  }

  static double _convertToGrams(double value, String unit) {
    switch (unit) {
      case 'g':
        return value;
      case 'mg':
        return value / 1000;
      case 'kg':
        return value * 1000;
      case 'ml':
      case 'l':
        // For liquids, assume 1 ml ≈ 1 g (water-like density)
        return unit == 'ml' ? value : value * 1000;
      default:
        return 0;
    }
  }

  /// Calculates nutrition for a selected portion.
  /// 
  /// Formula: valueForPortion = (valuePer100g / 100) × selectedGrams
  static double calculateForPortion(
    double valuePer100g,
    double selectedGrams,
  ) {
    if (selectedGrams <= 0) return 0;
    return (valuePer100g / 100) * selectedGrams;
  }

  /// Extracts per-100g nutrition from OpenFoodFacts nutriments object.
  /// Returns map like {'protein': 10, 'carbs': 50, 'fat': 15, 'sugar': 5, 'salt': 0.5}
  static Map<String, double> extractMacrosPer100g(Map<String, dynamic> product) {
    final nutriments = product['nutriments'] as Map<String, dynamic>?;
    if (nutriments == null) return {};

    final macros = <String, double>{};

    // Common macro field patterns in OpenFoodFacts
    const fieldMappings = {
      'protein': ['proteins_100g', 'protein_100g'],
      'carbs': ['carbohydrates_100g', 'carbs_100g'],
      'fat': ['fat_100g'],
      'sugar': ['sugars_100g', 'sugar_100g'],
      'salt': ['salt_100g', 'sodium_100g'], // sodium ≈ salt (roughly)
      'fiber': ['fiber_100g', 'fibre_100g'],
    };

    for (final entry in fieldMappings.entries) {
      final key = entry.key;
      final fields = entry.value;
      for (final field in fields) {
        final val = nutriments[field];
        if (val is num) {
          macros[key] = val.toDouble();
          break;
        }
      }
    }

    return macros;
  }

  /// Gets calories per 100g from nutriments.
  static double getCaloriesPer100g(Map<String, dynamic> product) {
    final nutriments = product['nutriments'] as Map<String, dynamic>?;
    if (nutriments == null) return 0;

    final calorieFields = ['energy-kcal_100g', 'energy_100g', 'calories_100g'];
    for (final field in calorieFields) {
      final val = nutriments[field];
      if (val is num) return val.toDouble();
    }

    return 0;
  }

  /// Formats gram value with portion context.
  /// Example: "245 g (70% of product)"
  static String formatPortionDescription(
    double selectedGrams,
    double totalProductWeightGrams,
  ) {
    if (totalProductWeightGrams <= 0) {
      return '${selectedGrams.toStringAsFixed(0)} g (estimated)';
    }

    final percent = (selectedGrams / totalProductWeightGrams * 100).toStringAsFixed(0);
    return '${selectedGrams.toStringAsFixed(0)} g ($percent% of product)';
  }

  /// Calculates portion percentage (5-200).
  static double calculatePortionPercent(
    double selectedGrams,
    double totalProductWeightGrams,
  ) {
    if (totalProductWeightGrams <= 0) return 100;
    return (selectedGrams / totalProductWeightGrams) * 100;
  }

  /// Reverse: gets selectedGrams from portionPercent.
  static double selectedGramsFromPercent(
    double portionPercent,
    double totalProductWeightGrams,
  ) {
    if (totalProductWeightGrams <= 0) return 100;
    return totalProductWeightGrams * (portionPercent / 100);
  }
}
