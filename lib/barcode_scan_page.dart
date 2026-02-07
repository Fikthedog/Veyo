// Full-screen barcode scanner page using mobile_scanner.
// - Scans EAN-13 / UPC barcodes in real time.
// - On a successful scan it fetches product info from Open Food Facts v2
//   and shows a popup with product name, additives and image.
// - Shows full product details and an Add button to persist scans to Hive.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:yuka_clone/additive_repository.dart';
import 'package:yuka_clone/additive_detail_modal.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:yuka_clone/models/scan.dart';
import 'package:yuka_clone/services/food_preferences_matcher.dart';
import 'package:yuka_clone/widgets/food_warning_banner.dart';
import 'package:yuka_clone/models/user_preferences.dart';
import 'package:yuka_clone/services/nutrition_calculator.dart';

class BarcodeScanPage extends StatefulWidget {
  const BarcodeScanPage({super.key});

  @override
  State<BarcodeScanPage> createState() => _BarcodeScanPageState();
}

// Widget to display full product details inside bottom sheet
class ProductDetailsSheet extends StatefulWidget {
  final Map<String, dynamic> product;
  final ScrollController controller;
  const ProductDetailsSheet({required this.product, required this.controller, super.key});

  @override
  State<ProductDetailsSheet> createState() => _ProductDetailsSheetState();
}

class _ProductDetailsSheetState extends State<ProductDetailsSheet> {
  final AdditiveRepository _addRepo = AdditiveRepository();
  List<String>? _additiveNames;
  bool _loadingAdditives = false;
  int _quantity = 1;
  List<PreferenceWarning> _warnings = [];
  
  // Nutrition weight & portion tracking
  late double totalProductWeightGrams;
  late bool weightIsEstimated;
  late double portionPercent; // 5-200
  late double caloriesPer100g;
  late Map<String, double> macrosPer100g;
  late double selectedGrams;
  
  // Serving-based nutrition (NEW)
  double? servingQuantity;
  String? servingQuantityUnit;
  String? servingSize;
  double? caloriesPerServing;
  Map<String, double>? macrosPerServing;

  @override
  void initState() {
    super.initState();
    // Extract product weight and nutrition data
    final (weight, isEstimated) = NutritionCalculator.extractProductWeightGrams(widget.product);
    totalProductWeightGrams = weight;
    weightIsEstimated = isEstimated;
    portionPercent = 100.0; // Start at 100% of product
    caloriesPer100g = NutritionCalculator.getCaloriesPer100g(widget.product);
    macrosPer100g = NutritionCalculator.extractMacrosPer100g(widget.product);
    selectedGrams = NutritionCalculator.selectedGramsFromPercent(portionPercent, totalProductWeightGrams);

    // Extract serving information
    final (servQty, servUnit, servText) = NutritionCalculator.extractServingInfo(widget.product);
    servingQuantity = servQty;
    servingQuantityUnit = servUnit;
    servingSize = servText;
    
    // Convert to per-serving if serving data exists
    if (servingQuantity != null && servingQuantity! > 0) {
      caloriesPerServing = NutritionCalculator.convertCaloriesToPerServing(caloriesPer100g, servingQuantity);
      macrosPerServing = NutritionCalculator.convertMacrosToPerServing(macrosPer100g, servingQuantity);
    }

    _loadAdditives();
    _computeWarnings();
    // ignore: avoid_print
    print('ProductDetailsSheet init keys: ${widget.product.keys.toList()}');
  }

  Future<void> _loadAdditives() async {
    final atags = widget.product['additives_tags'];
    List<String> codes = [];
    if (atags is List) codes = atags.whereType<String>().toList();
    if (codes.isEmpty && widget.product['additives'] is String) {
      codes = (widget.product['additives'] as String)
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }
    if (codes.isEmpty) return;
    setState(() => _loadingAdditives = true);
    try {
      final names = await _addRepo.namesFromCodes(codes);
      if (mounted) setState(() => _additiveNames = names);
    } catch (_) {
      // ignore
    } finally {
      if (mounted) setState(() => _loadingAdditives = false);
    }
  }

  Future<void> _computeWarnings() async {
    try {
      final prefsBox = Hive.box<UserPreferences>('user_preferences');
      final userPrefs = prefsBox.get('current_user');
      if (userPrefs == null || userPrefs.preferences.isEmpty) return;

      final warnings = FoodPreferencesMatcher.analyzeProduct(
        product: widget.product,
        preferences: userPrefs.preferences,
      );

      if (mounted) {
        setState(() {
          _warnings = warnings;
        });
      }
    } catch (_) {
      // Silently ignore errors in warning computation
    }
  }

  Future<void> _showPortionPicker({
    required String barcode,
    required String name,
    required String brand,
    required List<String> additives,
    required List<String> nutrients,
    required double baseCalories,
    String? imageUrl,
    double? servingQuantity,
    String? servingQuantityUnit,
    String? servingSize,
    double? caloriesPerServing,
    Map<String, double>? macrosPerServing,
  }) async {
    double localPortionPercent = portionPercent;

    // Determine if we should use serving-based or product-weight-based display
    final hasServingData = servingQuantity != null && servingQuantity > 0;
    double localServingMultiplier = 1.0; // 1.0 = 1 serving, 0.5 = 0.5 serving, 2.0 = 2 servings

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(12))),
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setLocalState) {
          // Calculate nutrition based on serving or product weight
          final displayCalories = hasServingData && caloriesPerServing != null
              ? caloriesPerServing * localServingMultiplier
              : NutritionCalculator.calculateForPortion(
                  caloriesPer100g,
                  NutritionCalculator.selectedGramsFromPercent(localPortionPercent, totalProductWeightGrams),
                );

          final displayMacros = hasServingData && macrosPerServing != null
              ? macrosPerServing.map((k, v) => MapEntry(k, v * localServingMultiplier))
              : macrosPer100g.isEmpty
                  ? <String, double>{}
                  : macrosPer100g.map((k, v) => MapEntry(k, NutritionCalculator.calculateForPortion(v, NutritionCalculator.selectedGramsFromPercent(localPortionPercent, totalProductWeightGrams))));

          final selectedGrams = hasServingData && servingQuantity != null
              ? servingQuantity * localServingMultiplier
              : NutritionCalculator.selectedGramsFromPercent(localPortionPercent, totalProductWeightGrams);

          final portionLabel = hasServingData
              ? NutritionCalculator.formatServingDescription(servingQuantity, servingQuantityUnit, servingSize)
              : NutritionCalculator.formatPortionDescription(selectedGrams, totalProductWeightGrams);

          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text('Select Portion Size', style: Theme.of(ctx).textTheme.titleMedium),
                const SizedBox(height: 12),

                // Portion info
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        hasServingData
                            ? Text('${localServingMultiplier.toStringAsFixed(1)} serving${localServingMultiplier == 1 ? '' : 's'}')
                            : Text('${localPortionPercent.toStringAsFixed(0)}% of product'),
                        if (weightIsEstimated && !hasServingData)
                          const Text('≈ estimated', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                    Text(
                      '${selectedGrams.toStringAsFixed(0)} g',
                      style: Theme.of(ctx).textTheme.titleSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Slider
                hasServingData
                    ? Slider(
                        value: localServingMultiplier,
                        min: 0.05,
                        max: 2.0,
                        divisions: 39,
                        label: '${localServingMultiplier.toStringAsFixed(2)}x',
                        onChanged: (v) => setLocalState(() => localServingMultiplier = v),
                      )
                    : Slider(
                        value: localPortionPercent,
                        min: 5,
                        max: 200,
                        divisions: 39,
                        label: '${localPortionPercent.toStringAsFixed(0)}%',
                        onChanged: (v) => setLocalState(() => localPortionPercent = v),
                      ),
                const SizedBox(height: 12),

                // Calculated nutrition display
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Based on $portionLabel',
                          style: Theme.of(ctx).textTheme.bodySmall?.copyWith(color: Colors.grey),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${displayCalories.toStringAsFixed(0)} kcal',
                          style: Theme.of(ctx).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        if (displayMacros.isNotEmpty)
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: displayMacros.entries.map((e) {
                              return Chip(label: Text('${e.key}: ${e.value.toStringAsFixed(1)}g'));
                            }).toList(),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Quantity multiplier
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Repeat'),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () {
                            if (_quantity > 1) setLocalState(() => _quantity--);
                          },
                        ),
                        Text('$_quantity', style: const TextStyle(fontSize: 16)),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () {
                            setLocalState(() => _quantity++);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          // Save scan with calculated nutrition
                          final box = Hive.box<Scan>('scans');
                          final finalSelectedGrams = hasServingData && servingQuantity != null
                              ? servingQuantity * localServingMultiplier
                              : NutritionCalculator.selectedGramsFromPercent(localPortionPercent, totalProductWeightGrams);

                          final scan = Scan(
                            barcode: barcode,
                            name: name,
                            brand: brand,
                            additives: additives,
                            calories: displayCalories,
                            timestamp: DateTime.now(),
                            quantity: _quantity,
                            nutrients: nutrients,
                            imageUrl: imageUrl,
                            totalProductWeightGrams: totalProductWeightGrams,
                            selectedGrams: finalSelectedGrams,
                            portionPercent: hasServingData ? (finalSelectedGrams / (servingQuantity ?? 1) * 100) : localPortionPercent,
                            caloriesPer100g: caloriesPer100g,
                            macrosPer100g: macrosPer100g,
                            weightIsEstimated: weightIsEstimated,
                            servingQuantity: servingQuantity,
                            servingQuantityUnit: servingQuantityUnit,
                            servingSize: servingSize,
                            caloriesPerServing: caloriesPerServing,
                            macrosPerServing: macrosPerServing,
                          );
                          await box.add(scan);
                          if (!mounted) return;
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Added to scans')),
                          );
                        },
                        child: const Text('Confirm Add'),
                      ),
                    ),
                  ],
                ),
              ]),
            ),
          );
        });
      },
    );
  }

  String? _getString(List<String> keys) {
    for (final k in keys) {
      final v = widget.product[k];
      if (v != null && v.toString().trim().isNotEmpty) return v.toString();
    }
    return null;
  }

  Widget _nutritionRow(String label, List<String> keys) {
    final nutriments = widget.product['nutriments'] as Map<String, dynamic>?;
    String val = '—';
    
    if (nutriments != null) {
      for (final k in keys) {
        final v = nutriments[k];
        if (v != null) {
          // If serving data exists, convert per-100g to per-serving
          final per100g = v is num ? v.toDouble() : double.tryParse(v.toString());
          if (per100g != null && servingQuantity != null && servingQuantity! > 0) {
            final servingFactor = servingQuantity! / 100;
            final perServing = per100g * servingFactor;
            val = '${perServing.toStringAsFixed(1)}';
          } else {
            val = v.toString();
          }
          break;
        }
      }
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label), Text(val)]),
    );
  }

  List<String> _extractAdditiveCodes() {
    final atags = widget.product['additives_tags'];
    List<String> codes = [];
    if (atags is List) {
      codes = atags.whereType<String>().toList();
    } else if (widget.product['additives'] is String) {
      codes = (widget.product['additives'] as String)
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }
    return codes;
  }

  Widget _buildAdditiveChips() {
    final codes = _extractAdditiveCodes();
    if (codes.isEmpty) return const Text('No additive information');
    return Wrap(
      spacing: 8.0,
      runSpacing: 8.0,
      children: codes.map((code) {
        final displayName = _additiveNames?.firstWhere(
          (name) => name.toLowerCase().contains(code.toLowerCase()) || code.toLowerCase().contains('e') && code.isNotEmpty,
          orElse: () => code,
        ) ?? code;
        return ActionChip(
          label: Text(displayName),
          onPressed: () {
            showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.white,
              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(12))),
              builder: (ctx) => AdditiveDetailModal(code: code, displayName: displayName),
            );
          },
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rawImage = (widget.product['image_front_url'] ?? widget.product['image_url'])?.toString();
    String? imageUrl;
    if (rawImage != null && rawImage.isNotEmpty) {
      if (rawImage.startsWith('//')) {
        imageUrl = 'https:$rawImage';
      } else if (rawImage.startsWith('http')) {
        imageUrl = rawImage;
      } else {
        // If it's a relative path, prefix with OpenFoodFacts host
        imageUrl = 'https://world.openfoodfacts.org$rawImage';
      }
    }
    final title = _getString(['product_name', 'product_name_en', 'product_name_fr']) ?? 'Unknown product';
    final brands = _getString(['brands']) ?? '—';

    return Container(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(context).pop())]),
          const SizedBox(height: 8),
          if (_warnings.isNotEmpty)
            FoodWarningBanner(warnings: _warnings),
          Expanded(
            child: SingleChildScrollView(
              controller: widget.controller,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Card(child: ListTile(title: const Text('Brand(s)'), subtitle: Text(brands))),
                Card(child: SizedBox(height: 220, child: imageUrl != null ? CachedNetworkImage(imageUrl: imageUrl, fit: BoxFit.contain, placeholder: (_, __) => const Center(child: CircularProgressIndicator()), errorWidget: (_, __, ___) => const Icon(Icons.broken_image)) : const Center(child: Icon(Icons.image_not_supported, size: 48)))),
                Card(child: ListTile(title: const Text('Ingredients'), subtitle: Text(_getString(['ingredients_text', 'ingredients_text_en']) ?? 'No ingredient information'))),
                Card(child: ListTile(title: const Text('Allergens'), subtitle: Text(_getString(['allergens', 'allergens_tags']) ?? 'No allergen information'))),
                Card(child: Padding(padding: const EdgeInsets.all(12.0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Additives', style: TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 8), _loadingAdditives ? const Text('Loading additives...') : _buildAdditiveChips()]))),
                Card(child: ListTile(title: const Text('Labels'), subtitle: Text(_getString(['labels']) ?? 'No labels'))),
                Card(child: Padding(padding: const EdgeInsets.all(12.0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (servingQuantity != null && servingQuantity! > 0)
                    Text('Nutrition (per serving: ${NutritionCalculator.formatServingDescription(servingQuantity, servingQuantityUnit, servingSize)})', style: const TextStyle(fontWeight: FontWeight.bold))
                  else
                    Text('Nutrition ${caloriesPer100g > 0 ? '(per 100g - reference)' : '(information unavailable)'}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  _nutritionRow('Calories (kcal)', ['energy-kcal_100g', 'energy-kcal_value', 'energy_100g']),
                  _nutritionRow('Fat (g)', ['fat_100g']),
                  _nutritionRow('Saturated fat (g)', ['saturated-fat_100g', 'saturated_fat_100g']),
                  _nutritionRow('Carbohydrates (g)', ['carbohydrates_100g', 'carbohydrates_value']),
                  _nutritionRow('Sugar (g)', ['sugars_100g', 'sugars_value']),
                  _nutritionRow('Proteins (g)', ['proteins_100g']),
                  _nutritionRow('Salt (g)', ['salt_100g', 'sodium_100g']),
                ]))),
              ]),
            ),
          ),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Row(children: [
              IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: () { if (_quantity>1) setState(()=>_quantity--); }),
              Text('$_quantity', style: const TextStyle(fontSize: 16)),
              IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: () { setState(()=>_quantity++); }),
            ]),
            ElevatedButton.icon(
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Add'),
              onPressed: () async {
                final barcode = (widget.product['code'] ?? widget.product['barcode'] ?? '')?.toString() ?? '';
                final name = _getString(['product_name', 'product_name_en', 'product_name_fr']) ?? 'Unknown product';
                final brand = _getString(['brands']) ?? '';
                // Persist additive codes (not display names) so Profile can look them up reliably
                final additives = _extractAdditiveCodes();

                // attempt to extract nutrients (heuristic)
                List<String> nutrients = [];
                final nutriments = widget.product['nutriments'] as Map<String, dynamic>?;
                if (nutriments != null) {
                  for (final k in nutriments.keys) {
                    final lk = k.toString().toLowerCase();
                    if (lk.contains('vitamin')) {
                      nutrients.add(k);
                    } else if (lk.contains('protein')) {
                      nutrients.add('Protein');
                    } else if (lk.contains('calcium')) {
                      nutrients.add('Calcium');
                    } else if (lk.contains('iron')) {
                      nutrients.add('Iron');
                    } else if (lk.contains('magnesium')) {
                      nutrients.add('Magnesium');
                    } else if (lk.contains('zinc')) {
                      nutrients.add('Zinc');
                    }
                  }
                }

                // attempt to extract calories (per 100g)
                double baseCalories = 0.0;
                if (nutriments != null) {
                  final cands = ['energy-kcal_100g','energy-kcal_value','energy_100g'];
                  for (final k in cands) {
                    final v = nutriments[k];
                    if (v is num) { baseCalories = v.toDouble(); break; }
                    if (v is String) {
                      final parsed = double.tryParse(v);
                      if (parsed != null) { baseCalories = parsed; break; }
                    }
                  }
                }

                // Extract serving information from Open Food Facts
                final (servingQty, servingUnit, servingText) = NutritionCalculator.extractServingInfo(widget.product);
                
                // Convert nutrition to per-serving if serving data exists
                double? caloriesPerServing;
                Map<String, double>? macrosPerServing;
                if (servingQty != null && servingQty > 0) {
                  caloriesPerServing = NutritionCalculator.convertCaloriesToPerServing(baseCalories, servingQty);
                  final macrosPer100g = NutritionCalculator.extractMacrosPer100g(widget.product);
                  macrosPerServing = NutritionCalculator.convertMacrosToPerServing(macrosPer100g, servingQty);
                }

                await _showPortionPicker(
                  barcode: barcode,
                  name: name,
                  brand: brand,
                  additives: additives,
                  nutrients: nutrients,
                  baseCalories: baseCalories,
                  imageUrl: imageUrl,
                  servingQuantity: servingQty,
                  servingQuantityUnit: servingUnit,
                  servingSize: servingText,
                  caloriesPerServing: caloriesPerServing,
                  macrosPerServing: macrosPerServing,
                );
              },
            ),
          ]),
        ],
      ),
    );
  }
}

class _BarcodeScanPageState extends State<BarcodeScanPage> {
  final MobileScannerController _cameraController = MobileScannerController(
    facing: CameraFacing.back,
  );

  String? _lastShownBarcode;
  bool _isProcessing = false;
  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    try {
      // best-effort stop; don't await inside dispose
      _cameraController.stop();
    } catch (_) {}
    _cameraController.dispose();
    super.dispose();
  }

  // onDetect uses the 2.x style signature: (Barcode barcode, MobileScannerArguments? args)
  void _onDetect(Barcode barcode, MobileScannerArguments? args) async {
    if (_isProcessing || _isDisposed) return;

    var raw = barcode.rawValue?.trim();
    if (raw == null || raw.isEmpty) return;

    // Accept typical barcode lengths for EAN/UPC (8,12,13)
    final isDigits = raw.codeUnits.every((c) => c >= 48 && c <= 57);
    final isEanUpc = (raw.length == 8 || raw.length == 12 || raw.length == 13) && isDigits;
    if (!isEanUpc) return;

    if (raw == _lastShownBarcode) return; // ignore consecutive duplicate

    _isProcessing = true;

    // Pause camera while we process to avoid duplicate callbacks
    try {
      await _cameraController.stop();
      // small delay to allow hardware to settle
      await Future.delayed(const Duration(milliseconds: 250));
    } catch (_) {}

    try {
      final product = await fetchProductByBarcode(raw);

      if (!mounted || _isDisposed) return;

      if (product != null) {
        _lastShownBarcode = raw;
        try {
          await _showProductDialog(product);
        } catch (_) {}
        // clear last shown after short delay so the same barcode can be rescanned later
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) _lastShownBarcode = null;
        });
      } else {
        if (mounted) {
          try {
            await showDialog<void>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Not found'),
                content: Text('Product with barcode $raw not found.'),
                actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('OK'))],
              ),
            );
          } catch (_) {}
          // allow rescanning soon after not-found
          Future.delayed(const Duration(seconds: 1), () {
            if (mounted) _lastShownBarcode = null;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        try {
          await showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Error'),
              content: Text('Error fetching product: $e'),
              actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('OK'))],
            ),
          );
        } catch (_) {}
      }
    } finally {
      // Resume camera only if the widget still exists
      if (mounted && !_isDisposed) {
        // small delay before restarting camera to improve reliability
        await Future.delayed(const Duration(milliseconds: 200));
        try {
          await _cameraController.start();
        } catch (_) {
          // If restarting fails, try again once
          try {
            await Future.delayed(const Duration(milliseconds: 300));
            await _cameraController.start();
          } catch (_) {}
        }
      }
      _isProcessing = false;
    }
  }

  Future<Map<String, dynamic>?> fetchProductByBarcode(String barcode) async {
    try {
      final uri = Uri.parse('https://world.openfoodfacts.org/api/v2/product/$barcode');
      final resp = await http.get(uri).timeout(const Duration(seconds: 15));
      if (resp.statusCode != 200) return null;
      final body = json.decode(resp.body) as Map<String, dynamic>;
      final status = body['status'] ?? 0;
      if (status == 1 && body['product'] is Map<String, dynamic>) {
        return body['product'] as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      // Don't rethrow; return null on any error to avoid crashes in callers.
      print('fetchProductByBarcode error: $e');
      return null;
    }
  }

  Future<void> _showProductDialog(Map<String, dynamic> product) async {
    if (!mounted) return;

    // Present a scrollable, expandable bottom sheet that shows full product details
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.9,
        minChildSize: 0.35,
        maxChildSize: 0.95,
        builder: (_, controller) => ProductDetailsSheet(product: product, controller: controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        top: false,
        bottom: false,
        child: Stack(
          children: [
            MobileScanner(
              controller: _cameraController,
              fit: BoxFit.cover,
              onDetect: _onDetect,
            ),

            // Top search bar for manual input
            Positioned(
              top: 32,
              left: 16,
              right: 16,
              child: Card(
                color: Colors.white70,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          style: const TextStyle(color: Colors.black87),
                          decoration: const InputDecoration(
                            hintText: 'Enter barcode',
                            border: InputBorder.none,
                          ),
                          onSubmitted: (val) {
                            if (val.trim().isEmpty) return;
                            if (!mounted) return;
                            Navigator.of(context).pushNamed('/product', arguments: val.trim());
                          },
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.search),
                        onPressed: () {},
                      )
                    ],
                  ),
                ),
              ),
            ),

            // Minimal overlay to center a scan region hint
            Align(
              alignment: Alignment.center,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.8,
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white54, width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
