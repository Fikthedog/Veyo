import 'package:hive/hive.dart';

@HiveType(typeId: 0)
class Scan extends HiveObject {
  @HiveField(0)
  String barcode;

  @HiveField(1)
  String name;

  @HiveField(2)
  String brand;

  @HiveField(3)
  List<String> additives;

  @HiveField(4)
  double calories; // Calculated calories for selected portion

  @HiveField(5)
  DateTime timestamp;

  @HiveField(6)
  int quantity; // Legacy: number of servings/items consumed

  @HiveField(7)
  List<String> nutrients;

  @HiveField(8)
  String? imageUrl;

  // Part 1: Product weight fields
  @HiveField(9)
  double totalProductWeightGrams; // Full product weight (0 if unknown)

  @HiveField(10)
  double selectedGrams; // User-selected portion in grams

  // Part 3: Portion-based fields
  @HiveField(11)
  double portionPercent; // 5-200 (percentage of full product)

  // Per-100g reference nutrition
  @HiveField(12)
  double caloriesPer100g;

  @HiveField(13)
  Map<String, double> macrosPer100g; // e.g., {'protein': 10, 'carbs': 50, 'fat': 15, 'sugar': 5, 'salt': 0.5}

  @HiveField(14)
  bool weightIsEstimated; // True if weight couldn't be extracted from OpenFoodFacts

  // Serving-based nutrition (NEW)
  @HiveField(15)
  double? servingQuantity; // e.g., 100 (from Open Food Facts serving_quantity)

  @HiveField(16)
  String? servingQuantityUnit; // e.g., "g", "ml" (from serving_quantity_unit)

  @HiveField(17)
  String? servingSize; // e.g., "1 cup (200 g)" (human-readable from serving_size)

  @HiveField(18)
  double? caloriesPerServing; // Calculated calories per serving (only if serving data exists)

  @HiveField(19)
  Map<String, double>? macrosPerServing; // Macros per serving (calculated from per-100g + serving data)

  Scan({
    required this.barcode,
    required this.name,
    required this.brand,
    required this.additives,
    required this.calories, // Now calculated, not per-100g
    required this.timestamp,
    this.quantity = 1,
    this.nutrients = const [],
    this.imageUrl,
    this.totalProductWeightGrams = 0,
    this.selectedGrams = 100,
    this.portionPercent = 100,
    this.caloriesPer100g = 0,
    this.macrosPer100g = const {},
    this.weightIsEstimated = false,
    this.servingQuantity,
    this.servingQuantityUnit,
    this.servingSize,
    this.caloriesPerServing,
    this.macrosPerServing,
  });
}

class ScanAdapter extends TypeAdapter<Scan> {
  @override
  final int typeId = 0;

  @override
  Scan read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      final field = reader.readByte();
      fields[field] = reader.read();
    }
    return Scan(
      barcode: fields[0] as String,
      name: fields[1] as String,
      brand: fields[2] as String,
      additives: (fields[3] as List).cast<String>(),
      calories: (fields[4] as num).toDouble(),
      timestamp: fields[5] as DateTime,
      quantity: fields[6] as int,
      nutrients: (fields[7] as List?)?.cast<String>() ?? <String>[],
      imageUrl: fields[8] as String?,
      totalProductWeightGrams: (fields[9] as num?)?.toDouble() ?? 0,
      selectedGrams: (fields[10] as num?)?.toDouble() ?? 100,
      portionPercent: (fields[11] as num?)?.toDouble() ?? 100,
      caloriesPer100g: (fields[12] as num?)?.toDouble() ?? 0,
      macrosPer100g: (fields[13] as Map?)?.cast<String, double>() ?? {},
      weightIsEstimated: (fields[14] as bool?) ?? false,
      servingQuantity: (fields[15] as num?)?.toDouble(),
      servingQuantityUnit: fields[16] as String?,
      servingSize: fields[17] as String?,
      caloriesPerServing: (fields[18] as num?)?.toDouble(),
      macrosPerServing: (fields[19] as Map?)?.cast<String, double>(),
    );
  }

  @override
  void write(BinaryWriter writer, Scan obj) {
    writer
      ..writeByte(20)
      ..writeByte(0)
      ..write(obj.barcode)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.brand)
      ..writeByte(3)
      ..write(obj.additives)
      ..writeByte(4)
      ..write(obj.calories)
      ..writeByte(5)
      ..write(obj.timestamp)
      ..writeByte(6)
      ..write(obj.quantity)
      ..writeByte(7)
      ..write(obj.nutrients)
      ..writeByte(8)
      ..write(obj.imageUrl)
      ..writeByte(9)
      ..write(obj.totalProductWeightGrams)
      ..writeByte(10)
      ..write(obj.selectedGrams)
      ..writeByte(11)
      ..write(obj.portionPercent)
      ..writeByte(12)
      ..write(obj.caloriesPer100g)
      ..writeByte(13)
      ..write(obj.macrosPer100g)
      ..writeByte(14)
      ..write(obj.weightIsEstimated)
      ..writeByte(15)
      ..write(obj.servingQuantity)
      ..writeByte(16)
      ..write(obj.servingQuantityUnit)
      ..writeByte(17)
      ..write(obj.servingSize)
      ..writeByte(18)
      ..write(obj.caloriesPerServing)
      ..writeByte(19)
      ..write(obj.macrosPerServing);
  }
}
