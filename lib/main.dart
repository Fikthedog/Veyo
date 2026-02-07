// Veyo - single-file Flutter app
// This file implements a minimal Yuka-like product lookup using Open Food Facts.
// - Allows entering a barcode
// - Fetches product from Open Food Facts API
// - Displays product sections in cards
// - Uses setState for state management

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:yuka_clone/barcode_scan_page.dart';
import 'package:yuka_clone/additive_repository.dart';
import 'package:yuka_clone/additive_detail_modal.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:yuka_clone/models/scan.dart';
import 'package:yuka_clone/profile_page.dart';
import 'package:yuka_clone/theme_controller.dart';

import 'package:yuka_clone/models/user_preferences.dart';
import 'package:yuka_clone/onboarding_screen.dart';
import 'package:yuka_clone/services/food_preferences_matcher.dart';
import 'package:yuka_clone/widgets/food_warning_banner.dart';
import 'package:yuka_clone/services/nutrition_calculator.dart';
// AdditiveRepository is now provided from lib/additive_repository.dart


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive and open the scans box
  await Hive.initFlutter();
  Hive.registerAdapter(ScanAdapter());
  Hive.registerAdapter(UserPreferencesAdapter());
  await Hive.openBox<Scan>('scans');
  await Hive.openBox<UserPreferences>('user_preferences');

  // Initialize theme mode from saved user preferences
  try {
    final prefsBox = Hive.box<UserPreferences>('user_preferences');
    final userPrefs = prefsBox.get('current_user');
    if (userPrefs != null) {
      ThemeController.instance.mode.value = userPrefs.darkMode ? ThemeMode.dark : ThemeMode.light;
    }
  } catch (_) {}

  FlutterError.onError = (FlutterErrorDetails details) {
    // Forward to the default handler which prints to console.
    FlutterError.presentError(details);
  };

  runZonedGuarded(() {
    runApp(const VeyoApp());
  }, (error, stack) {
    // Catch any uncaught async errors to avoid hard crashes; log them.
    // In a real app you may report these to an error-reporting service.
    // Avoid using context here because the app may not be mounted.
    // Print to console for developer visibility.
    // ignore: avoid_print
    print('Uncaught zone error: $error');
    // ignore: avoid_print
    print(stack);
  });
}

class VeyoApp extends StatefulWidget {
  const VeyoApp({super.key});

  @override
  State<VeyoApp> createState() => _VeyoAppState();
}

class _VeyoAppState extends State<VeyoApp> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.instance.mode,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'Veyo',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF73F74A)),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF73F74A), brightness: Brightness.dark),
            useMaterial3: true,
          ),
          themeMode: mode,
          home: const MainTabs(),
          routes: {
            // Product page route: accepts a barcode string as the argument
            '/product': (context) => const ProductLookupPage(),
          },
        );
      },
    );
  }
}

class MainTabs extends StatefulWidget {
  const MainTabs({super.key});

  @override
  State<MainTabs> createState() => _MainTabsState();
}

class _MainTabsState extends State<MainTabs> {
  int _index = 1; // center is scan by default
  bool _onboardingComplete = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _checkOnboarding();
  }

  Future<void> _checkOnboarding() async {
    try {
      final box = Hive.box<UserPreferences>('user_preferences');
      final userPrefs = box.get('current_user');
      setState(() {
        _onboardingComplete = userPrefs != null && (userPrefs.name?.isNotEmpty ?? false);
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _onboardingComplete = false;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!_onboardingComplete) {
      return OnboardingScreen(
        onComplete: () => setState(() => _onboardingComplete = true),
      );
    }

    final pages = [
      const ProfilePage(),
      const BarcodeScanPage(),
      const HistoryPage(),
    ];

    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          BottomNavigationBarItem(icon: Icon(Icons.qr_code_scanner), label: 'Scan'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
        ],
      ),
    );
  }
}

class FoodProfilePage extends StatelessWidget {
  const FoodProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Food Profile')),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<Scan>('scans').listenable(),
        builder: (context, box, _) {
          try {
            final scans = (Hive.box<Scan>('scans').values.toList()).cast<Scan>();
          final now = DateTime.now();

          List<Scan> scansSince(DateTime start) => scans.where((s) => s.timestamp.isAfter(start)).toList();

          final todayStart = DateTime(now.year, now.month, now.day);
          final weekStart = todayStart.subtract(Duration(days: now.weekday - 1));
          final monthStart = DateTime(now.year, now.month, 1);
          final yearStart = DateTime(now.year, 1, 1);

          final daily = scansSince(todayStart);
          final weekly = scansSince(weekStart);
          final monthly = scansSince(monthStart);
          final yearly = scansSince(yearStart);

          Map<String, int> additiveCounts(List<Scan> list) {
            final map = <String, int>{};
            for (final s in list) {
              for (final a in s.additives) {
                map[a] = (map[a] ?? 0) + s.quantity;
              }
            }
            return map;
          }

          Widget summaryCard(String title, List<Scan> list) {
            final totalCalories = list.fold<double>(0, (p, e) => p + e.calories * e.quantity);
            final totalItems = list.fold<int>(0, (p, e) => p + e.quantity);
            final totalScans = list.length;
            final additivesMap = additiveCounts(list);
            final uniqueAdditives = additivesMap.keys.length;
            return Card(
              child: ListTile(
                title: Text(title),
                subtitle: Text('Calories: ${totalCalories.toStringAsFixed(0)} • Items: $totalItems • Scans: $totalScans • Additives: $uniqueAdditives'),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              summaryCard('Today', daily),
              summaryCard('This week', weekly),
              summaryCard('This month', monthly),
              summaryCard('This year', yearly),
            ],
          );
          } catch (e, st) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Text('Error loading profile: $e'), const SizedBox(height:8), Text(st.toString())]),
            );
          }
        },
      ),
    );
  }
}

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<Scan>('scans').listenable(),
        builder: (context, box, _) {
          try {
            final scans = (Hive.box<Scan>('scans').values.toList()).cast<Scan>();
            scans.sort((a, b) => b.timestamp.compareTo(a.timestamp));
            if (scans.isEmpty) return const Center(child: Text('No scans yet'));
            return ListView.builder(
              itemCount: scans.length,
              itemBuilder: (ctx, i) {
                final s = scans[i];
                return ListTile(
                  title: Text(s.name),
                  subtitle: Text('${s.brand} • ${s.additives.join(', ')}'),
                  trailing: s.imageUrl != null && s.imageUrl!.isNotEmpty
                      ? SizedBox(width: 64, height: 64, child: CachedNetworkImage(imageUrl: s.imageUrl!, fit: BoxFit.cover, placeholder: (_, __) => const Center(child: CircularProgressIndicator()), errorWidget: (_, __, ___) => const Icon(Icons.broken_image)))
                      : Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text('${s.quantity}x'), Text('${s.calories.toStringAsFixed(0)} kcal')]),
                  onTap: () {
                    showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.white,
                      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(12))),
                      builder: (ctx) {
                        final codes = s.additives;
                        return Padding(
                          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
                          child: SingleChildScrollView(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(s.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(ctx).pop())]),
                                const SizedBox(height: 8),
                                if (s.imageUrl != null && s.imageUrl!.isNotEmpty) SizedBox(height: 180, child: CachedNetworkImage(imageUrl: s.imageUrl!, fit: BoxFit.contain, placeholder: (_, __) => const Center(child: CircularProgressIndicator()), errorWidget: (_, __, ___) => const Icon(Icons.broken_image))),
                                const SizedBox(height: 8),
                                Text('Brand: ${s.brand}'),
                                const SizedBox(height: 12),
                                // Portion information
                                if (s.totalProductWeightGrams > 0) ...[
                                  Card(
                                    color: Colors.blue.shade50,
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            NutritionCalculator.formatPortionDescription(
                                              s.selectedGrams,
                                              s.totalProductWeightGrams,
                                            ),
                                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                                          ),
                                          if (s.weightIsEstimated)
                                            const Text('≈ estimated weight', style: TextStyle(fontSize: 10, color: Colors.grey)),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                ],
                                const Text('Additives', style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                Wrap(spacing: 8, children: codes.map((c) => ActionChip(label: Text(c), onPressed: () { showModalBottomSheet(context: context, isScrollControlled: true, builder: (cctx) => AdditiveDetailModal(code: c)); })).toList()),
                                const SizedBox(height: 12),
                                Text('Calories: ${s.calories.toStringAsFixed(0)} kcal'),
                                const SizedBox(height: 8),
                                if (s.nutrients.isNotEmpty) ...[
                                  const Text('Nutrients', style: TextStyle(fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  ...s.nutrients.map((n) => Text(n)).toList(),
                                ],
                                const SizedBox(height: 12),
                              ]),
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            );
          } catch (e, st) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Text('Error loading history: $e'), const SizedBox(height:8), Text(st.toString())]),
            );
          }
        },
      ),
    );
  }
}

// The main page that allows barcode input and shows product details.
class ProductLookupPage extends StatefulWidget {
  const ProductLookupPage({super.key});

  @override
  State<ProductLookupPage> createState() => _ProductLookupPageState();
}

class _ProductLookupPageState extends State<ProductLookupPage> {
  final TextEditingController _controller = TextEditingController();
  Map<String, dynamic>? _product;
  bool _loading = false;
  String? _message;
  // Additives support
  final AdditiveRepository _additiveRepo = AdditiveRepository();
  List<String>? _additiveNames;
  bool _loadingAdditives = false;
  // Food preferences warnings
  List<PreferenceWarning> _warnings = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is String && args.isNotEmpty) {
        _controller.text = args;
        _fetchProduct(args);
      }
    });
  }

  // Fetch product by barcode from Open Food Facts API
  /// Fetch product by barcode from Open Food Facts API (v2)
  ///
  /// Using the v2 endpoint: https://world.openfoodfacts.org/api/v2/product/{barcode}
  /// The endpoint returns a JSON body with a `status` field (1 = found, 0 = not found)
  /// and a `product` object when found. We parse and store the `product` map.
  Future<void> _fetchProduct(String barcode) async {
    if (barcode.trim().isEmpty) return;
    setState(() {
      _loading = true;
      _message = null;
      _product = null;
    });

    try {
      // Use the v2 endpoint without .json suffix to match the API specification
      final uri = Uri.parse('https://world.openfoodfacts.org/api/v2/product/$barcode');
      final resp = await http.get(uri).timeout(const Duration(seconds: 15));
      if (resp.statusCode == 200) {
        final jsonBody = json.decode(resp.body) as Map<String, dynamic>;
        // Open Food Facts API returns 'status' 1 when found, 0 when not
        final status = jsonBody['status'] ?? 0;
        if (status == 1 && jsonBody['product'] != null) {
            setState(() {
              _product = jsonBody['product'] as Map<String, dynamic>;
              _additiveNames = null; // reset additive names for new product
              _warnings = []; // reset warnings
            });
            // Resolve additive names in background
            _loadAdditivesForProduct();
            // Compute warnings based on user preferences
            _computeWarnings();
        } else {
          setState(() {
            _message = 'Product not found. Try a different barcode.';
          });
        }
      } else {
        setState(() {
          _message = 'Failed to fetch product (status ${resp.statusCode}).';
        });
      }
    } on SocketException catch (_) {
      setState(() {
        _message = 'Network error: unable to reach the server. Check your connection.';
      });
    } on TimeoutException catch (_) {
      setState(() {
        _message = 'Request timed out. Try again later.';
      });
    } on FormatException catch (_) {
      setState(() {
        _message = 'Invalid response received from server.';
      });
    } catch (e) {
      setState(() {
        _message = 'Error fetching product: $e';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  // Load additive names for the currently loaded product (if any)
  Future<void> _loadAdditivesForProduct() async {
    if (_product == null) return;
    // Get additive codes from common fields
    List<String> codes = [];
    final atags = _product!['additives_tags'];
    if (atags is List) {
      codes = atags.whereType<String>().toList();
    } else {
      final addStr = _product!['additives'];
      if (addStr is String && addStr.trim().isNotEmpty) {
        // attempt to split by comma for a simple fallback
        codes = addStr.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
      }
    }

    if (codes.isEmpty) {
      setState(() {
        _additiveNames = null;
      });
      return;
    }

    setState(() {
      _loadingAdditives = true;
    });
    try {
      final names = await _additiveRepo.namesFromCodes(codes);
      setState(() {
        _additiveNames = names;
      });
    } catch (_) {
      setState(() {
        _additiveNames = null;
      });
    } finally {
      setState(() {
        _loadingAdditives = false;
      });
    }
  }

  // Helper to get a product field with fallbacks
  String? _getString(List<String> keys) {
    if (_product == null) return null;
    for (final k in keys) {
      final v = _product![k];
      if (v != null && v.toString().trim().isNotEmpty) return v.toString();
    }
    return null;
  }

  // Helper to get nutriment value (per 100g where possible)
  String? _nutriment(List<String> possibles) {
    if (_product == null) return null;
    final nutriments = _product!['nutriments'] as Map<String, dynamic>?;
    if (nutriments == null) return null;
    for (final key in possibles) {
      final v = nutriments[key];
      if (v != null) return v.toString();
    }
    return null;
  }

  /// Extracts a usable product image URL from multiple possible fields present
  /// in Open Food Facts v2 responses. The API may provide `image_front_url`,
  /// `image_url`, or a nested `images` map with variants. This helper tries
  /// several common locations and returns the first valid URL found.
  String? _extractImageUrl() {
    if (_product == null) return null;
    // Direct known fields
    final direct = _product!['image_front_url'] ?? _product!['image_url'];
    if (direct is String && direct.isNotEmpty) return direct;

    // Sometimes images are provided under 'selected_images' or 'images'
    final selected = _product!['selected_images'];
    if (selected is Map) {
      // Try front -> display
      try {
        final front = selected['front'];
        if (front is Map) {
          final display = front['display'];
          if (display is String && display.isNotEmpty) return display;
          if (display is Map) {
            // try language keys or 'default'
            for (final v in display.values) {
              if (v is String && v.isNotEmpty) return v;
            }
          }
        }
      } catch (_) {}
    }

    final images = _product!['images'];
    if (images is Map) {
      // Look for 'front' image variants
      final front = images['front'];
      if (front is Map) {
        // front may contain different sizes or languages
        final display = front['display'];
        if (display is String && display.isNotEmpty) return display;
        if (display is Map) {
          for (final v in display.values) {
            if (v is String && v.isNotEmpty) return v;
          }
        }
        // Some responses put `url` directly
        final url = front['url'];
        if (url is String && url.isNotEmpty) return url;
      }
    }

    return null;
  }

  Future<void> _computeWarnings() async {
    if (_product == null) return;
    try {
      final prefsBox = Hive.box<UserPreferences>('user_preferences');
      final userPrefs = prefsBox.get('current_user');
      if (userPrefs == null || userPrefs.preferences.isEmpty) return;

      final warnings = FoodPreferencesMatcher.analyzeProduct(
        product: _product!,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Veyo'),
        actions: [
          // Debug action: perform a low-level HttpClient network test and show results.
          IconButton(
            tooltip: 'Network test',
            icon: const Icon(Icons.cloud_done),
            onPressed: _lowLevelNetworkTest,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // Barcode input and fetch button
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Enter barcode',
                      hintText: 'e.g. 7622210449283',
                    ),
                    onSubmitted: (v) => _fetchProduct(v),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _loading ? null : () => _fetchProduct(_controller.text),
                  child: const Text('Search'),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Loading indicator
            if (_loading) const LinearProgressIndicator(),

            // Message area (not found or error)
            if (!_loading && _message != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: Text(
                  _message!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),

            // Food preferences warning banner
            if (_warnings.isNotEmpty)
              FoodWarningBanner(warnings: _warnings),

            // Product details
            Expanded(
              child: _product == null
                  ? Center(
                      child: Text(
                        _loading ? 'Loading...' : 'Enter a barcode and tap Search',
                        style: const TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  : SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Product name card
                          Card(
                            child: ListTile(
                              title: Text(
                                _getString(['product_name', 'product_name_en', 'product_name_fr']) ?? 'Unknown product',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(_getString(['generic_name']) ?? ''),
                            ),
                          ),

                          // Brands card
                          Card(
                            child: ListTile(
                              title: const Text('Brand(s)'),
                              subtitle: Text(_getString(['brands']) ?? '—'),
                            ),
                          ),

                          // Image card
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Text('Image', style: TextStyle(fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    height: 220,
                                    child: _buildProductImage(),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Ingredients card
                          Card(
                            child: ListTile(
                              title: const Text('Ingredients'),
                              subtitle: Text(_getString(['ingredients_text', 'ingredients_text_en']) ?? 'No ingredient information'),
                            ),
                          ),

                          // Allergens card
                          Card(
                            child: ListTile(
                              title: const Text('Allergens'),
                              subtitle: Text(_getString(['allergens', 'allergens_tags']) ?? 'No allergen information'),
                            ),
                          ),

                          // Additives card
                          Card(
                            child: ListTile(
                              title: const Text('Additives'),
                              subtitle: _loadingAdditives
                                  ? const Text('Loading additives...')
                                  : Text(_additiveNames != null
                                      ? _additiveNames!.join(', ')
                                      : (_getAdditives() ?? 'No additive information')),
                            ),
                          ),

                          // Labels card
                          Card(
                            child: ListTile(
                              title: const Text('Labels'),
                              subtitle: Text(_getString(['labels']) ?? 'No labels'),
                            ),
                          ),

                          // Nutrition card
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Nutrition (per 100g)', style: TextStyle(fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  _nutritionRow('Calories (kcal)', ['energy-kcal_100g', 'energy-kcal_value', 'energy_100g']),
                                  _nutritionRow('Fat (g)', ['fat_100g']),
                                  _nutritionRow('Saturated fat (g)', ['saturated-fat_100g', 'saturated_fat_100g']),
                                  _nutritionRow('Carbohydrates (g)', ['carbohydrates_100g', 'carbohydrates_value']),
                                  _nutritionRow('Sugar (g)', ['sugars_100g', 'sugars_value']),
                                  _nutritionRow('Proteins (g)', ['proteins_100g']),
                                  _nutritionRow('Salt (g)', ['salt_100g', 'sodium_100g']),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // Builds the product image widget with placeholder support.
  Widget _buildProductImage() {
    final imageUrl = _extractImageUrl() ?? _getString(['image_front_url', 'image_url']);
    if (imageUrl == null) {
      // Placeholder if no image exists
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.image_not_supported, size: 64, color: Colors.grey),
            SizedBox(height: 8),
            Text('No image available', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    // CachedNetworkImage used for caching and placeholder
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.contain,
      placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
      errorWidget: (context, url, error) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.broken_image, size: 48, color: Colors.grey),
            SizedBox(height: 8),
            Text('Failed to load image', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  // Build a single nutrition row
  Widget _nutritionRow(String label, List<String> keys) {
    final val = _nutriment(keys);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(val ?? '—'),
        ],
      ),
    );
  }

  // Extract additives string from product if possible
  String? _getAdditives() {
    if (_product == null) return null;
    final additives = _product!['additives_tags'];
    if (additives is List && additives.isNotEmpty) {
      return additives.join(', ');
    }
    final addTxt = _product!['additives'] ?? _product!['additives_original_tags'];
    if (addTxt != null) return addTxt.toString();
    return null;
  }
  /// Run a low-level HttpClient request to the API and show detailed errors.
  Future<void> _lowLevelNetworkTest() async {
    setState(() {
      _loading = true;
      _message = null;
    });
    HttpClient? client;
    try {
      client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 10);
      final uri = Uri.parse('https://world.openfoodfacts.org/api/v2/product/3017624010701');
      final request = await client.getUrl(uri).timeout(const Duration(seconds: 10));
      final response = await request.close().timeout(const Duration(seconds: 10));
      final status = response.statusCode;
      final body = await response.transform(utf8.decoder).join().timeout(const Duration(seconds: 5));
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Network test result'),
          content: SingleChildScrollView(child: Text('Status: $status\n\n${body.length > 400 ? body.substring(0,400) + "\n..." : body}')),
          actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('OK'))],
        ),
      );
    } on SocketException catch (e, st) {
      await _showError('SocketException: $e\n$st');
    } on TimeoutException catch (e, st) {
      await _showError('TimeoutException: $e\n$st');
    } catch (e, st) {
      await _showError('Error: $e\n$st');
    } finally {
      client?.close(force: true);
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _showError(String text) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Network test failed'),
        content: SingleChildScrollView(child: Text(text)),
        actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('OK'))],
      ),
    );
  }

}
