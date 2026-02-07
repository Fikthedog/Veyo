import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:yuka_clone/models/user_preferences.dart';
import 'package:yuka_clone/models/scan.dart';
import 'package:yuka_clone/theme_controller.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _nameController = TextEditingController();
  final Set<String> _preferences = {};
  bool _darkMode = false;

  static const commonPreferences = ['Vegan', 'Vegetarian', 'Halal', 'Kosher', 'Organic', 'Gluten-Free'];

  UserPreferences? _prefs;

  @override
  void initState() {
    super.initState();
    try {
      final box = Hive.box<UserPreferences>('user_preferences');
      _prefs = box.get('current_user');
      _nameController.text = _prefs?.name ?? '';
      _preferences.addAll(_prefs?.preferences ?? []);
      _darkMode = _prefs?.darkMode ?? false;
    } catch (_) {}
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    try {
      final box = Hive.box<UserPreferences>('user_preferences');
      final prefs = _prefs ?? UserPreferences();
      prefs.name = _nameController.text.trim();
      prefs.preferences = _preferences.toList();
      prefs.darkMode = _darkMode;
      await box.put('current_user', prefs);
      ThemeController.instance.mode.value = _darkMode ? ThemeMode.dark : ThemeMode.light;
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings saved')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error saving: $e')));
    }
  }

  Future<void> _eraseAccount() async {
    final confirmed = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Erase account'),
      content: const Text('This will delete your preferences and all saved scans. This cannot be undone.'),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Erase', style: TextStyle(color: Colors.red))),
      ],
    ));

    if (confirmed != true) return;

    try {
      final prefsBox = Hive.box<UserPreferences>('user_preferences');
      final scansBox = Hive.box<Scan>('scans');
      await prefsBox.delete('current_user');
      await scansBox.clear();
      ThemeController.instance.mode.value = ThemeMode.system;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account erased. Restart the app to complete onboarding.')));
        Navigator.of(context).popUntil((r) => r.isFirst);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error erasing account: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _nameController,
                decoration: InputDecoration(labelText: 'Name', prefixIcon: const Icon(Icons.person)),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Dark mode'),
                value: _darkMode,
                onChanged: (v) => setState(() => _darkMode = v),
              ),
              const SizedBox(height: 12),
              const Text('Food Preferences', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: commonPreferences.map((pref) {
                  final selected = _preferences.contains(pref);
                  return FilterChip(
                    label: Text(pref),
                    selected: selected,
                    onSelected: (val) => setState(() {
                      if (val) _preferences.add(pref); else _preferences.remove(pref);
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: const Text('Save'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                onPressed: _eraseAccount,
                child: const Text('Erase account', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
