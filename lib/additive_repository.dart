import 'dart:convert';

import 'package:http/http.dart' as http;

/// Repository that fetches OpenFoodFacts additives facets JSON and maps additive
/// codes to English names. The parsed map is cached in memory for performance.
class AdditiveRepository {
  final Map<String, String> _cache = {};
  bool _loaded = false;

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    try {
      final uri = Uri.parse('https://world.openfoodfacts.org/facets/additives.json');
      final resp = await http.get(uri).timeout(const Duration(seconds: 15));
      if (resp.statusCode != 200) return;
      final body = json.decode(resp.body);

      // Recursively search the decoded JSON for additive entries.
      void walk(dynamic node) {
        if (node is List) {
          for (final it in node) { walk(it); }
        } else if (node is Map<String, dynamic>) {
          // Common pattern: objects with 'id' and 'name' or 'name_en'
          final id = node['id'] ?? node['code'] ?? node['tag'];
          final name = node['name_en'] ?? node['name'] ?? node['title'] ?? node['text'];
          if (id != null && name != null) {
            final key = id.toString();
            final value = name.toString();
            _cache[key] = value;
            // also store variant without language prefix if present (en:...)
            if (key.contains(':')) _cache[key.split(':').last] = value;
          }

          // If this map contains a 'values' array (facets format), inspect it
          if (node['values'] is List) walk(node['values']);

          // Also inspect all child values
          for (final v in node.values) {
            if (v is Map || v is List) walk(v);
          }
        }
      }

      walk(body);
      _loaded = true;
    } catch (_) {
      // best-effort; leave _cache empty
    }
  }

  /// Translates additive codes (e.g. "en:e100" or "e100") to human-readable
  /// English names when possible. Falls back to the original code when unknown.
  Future<List<String>> namesFromCodes(List<String> codes) async {
    await _ensureLoaded();
    return codes.map((c) {
      final key = c.toString();
      if (_cache.containsKey(key)) return _cache[key]!;
      final alt = key.contains(':') ? key.split(':').last : key;
      return _cache[alt] ?? key;
    }).toList();
  }
}
