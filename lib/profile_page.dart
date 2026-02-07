import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:yuka_clone/models/scan.dart';
import 'package:yuka_clone/models/user_preferences.dart';
import 'package:yuka_clone/additive_detail_modal.dart';
import 'package:yuka_clone/settings_page.dart';
import 'package:yuka_clone/additive_overrides.dart';

enum Period { today, week, month, year }

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> with TickerProviderStateMixin {
  Period _period = Period.today;
  late TabController _tabController;
  late AnimationController _animCtrl;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        _animCtrl.forward(from: 0);
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _tabController.dispose();
    super.dispose();
  }

  DateTime _startForPeriod(Period p) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    switch (p) {
      case Period.today:
        return today;
      case Period.week:
        return today.subtract(Duration(days: now.weekday - 1));
      case Period.month:
        return DateTime(now.year, now.month, 1);
      case Period.year:
        return DateTime(now.year, 1, 1);
    }
  }

  Map<String, int> _aggregateAdditives(List<Scan> scans) {
    final map = <String, int>{};
    for (final s in scans) {
      for (final a in s.additives) {
        map[a] = (map[a] ?? 0) + s.quantity;
      }
    }
    return map;
  }

  Map<String, int> _aggregateNutrients(List<Scan> scans) {
    final map = <String, int>{};
    for (final s in scans) {
      for (final n in s.nutrients) {
        map[n] = (map[n] ?? 0) + s.quantity;
      }
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    // Get user name from preferences
    String? userName;
    try {
      final prefsBox = Hive.box<UserPreferences>('user_preferences');
      final userPrefs = prefsBox.get('current_user');
      userName = userPrefs?.name;
    } catch (_) {}

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.settings),
          onPressed: () {
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsPage()));
          },
        ),
        title: Text(userName != null ? 'Welcome back, $userName' : 'Profile'),
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<Scan>('scans').listenable(),
        builder: (context, box, _) {
          final all = Hive.box<Scan>('scans').values.toList().cast<Scan>();
          final start = _startForPeriod(_period);
          final scans = all.where((s) => s.timestamp.isAfter(start)).toList();
          final totalCalories = scans.fold<double>(0, (p, e) => p + e.calories * e.quantity);

          final additives = _aggregateAdditives(scans);
          final nutrients = _aggregateNutrients(scans);

          // include salt count into unhealthy view by checking nutriments presence
          int saltCount = 0;
          for (final s in scans) {
            // Approximate salt presence by checking if Scan.nutrients contains 'salt' or similar.
            final hasSalt = s.nutrients.any((n) => n.toString().toLowerCase().contains('salt'));
            if (hasSalt) saltCount += s.quantity;
          }

          Map<String, int> dataMap;
          if (_tabController.index == 0) {
            dataMap = nutrients;
          } else {
            dataMap = Map<String,int>.from(additives);
            if (saltCount > 0) {
              dataMap['Salt'] = (dataMap['Salt'] ?? 0) + saltCount;
            }
          }

          // Build chart sections and legends
          final isUnhealthy = _tabController.index == 1;
          List<MapEntry<String, int>> entries = dataMap.entries.toList();
          
          // For Unhealthy tab: filter additives with rating >= 5 from additive_overrides.dart
          if (isUnhealthy) {
            entries = entries.where((entry) {
              // Look up additive code in overrides
              final override = additiveOverrides[entry.key];
              if (override == null) return false; // Not in overrides, skip
              final rating = override['rating'] as int? ?? 0;
              return rating >= 5; // Only unhealthy (rating >= 5)
            }).toList();
            
            // Sort by: highest rating first, then by frequency (count) descending
            entries.sort((a, b) {
              final ratingA = (additiveOverrides[a.key]?['rating'] as int?) ?? 0;
              final ratingB = (additiveOverrides[b.key]?['rating'] as int?) ?? 0;
              final ratingCmp = ratingB.compareTo(ratingA); // Higher rating first
              if (ratingCmp != 0) return ratingCmp;
              return b.value.compareTo(a.value); // Then higher frequency first
            });
          } else {
            // For Healthy tab: show all aggregated nutrients
            entries.sort((a, b) => b.value.compareTo(a.value));
          }

          final sections = <PieChartSectionData>[];
          final legends = <Widget>[];
          int idx = 0;
          final totalOccurrences = entries.fold<int>(0, (p, e) => p + e.value);
          
          for (final entry in entries) {
            final code = entry.key;
            final count = entry.value;
            if (count <= 0) continue;
            
            final value = count.toDouble();
            final color = Colors.primaries[idx % Colors.primaries.length];
            sections.add(PieChartSectionData(
              value: value,
              color: color,
              radius: 70,
              title: '',
              showTitle: false,
            ));
            
            final percent = totalOccurrences > 0 ? (count / totalOccurrences * 100) : 0.0;
            
            if (isUnhealthy) {
              // Unhealthy tab: display from additive_overrides.dart
              final override = additiveOverrides[code];
              final name = override?['name'] as String? ?? code;
              final description = override?['description'] as String? ?? '';
              final risks = override?['risks'] as String? ?? '';
              final rating = override?['rating'] as int? ?? 0;
              
              legends.add(
                Card(
                  child: InkWell(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (ctx) => AdditiveDetailModal(code: code),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Container(width: 12, height: 12, color: color),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '$name (${count}) — ${percent.toStringAsFixed(0)}%',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ]),
                          const SizedBox(height: 8),
                          Text(description, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
                          if (risks.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text('Risk: $risks', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.orange)),
                          ],
                          const SizedBox(height: 6),
                          Chip(label: Text('Rating: $rating/10'), backgroundColor: Colors.orange.shade100),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            } else {
              // Healthy tab: simple legend for nutrients
              legends.add(
                InkWell(
                  child: Row(children: [
                    Container(width: 12, height: 12, color: color),
                    const SizedBox(width: 8),
                    Expanded(child: Text('$code (${count}) — ${percent.toStringAsFixed(0)}%', overflow: TextOverflow.ellipsis)),
                  ]),
                ),
              );
            }
            idx++;
          }

          // If no data, show placeholder
          Widget donut;
          if (sections.isEmpty) {
            donut = SizedBox(
              height: 200,
              child: Center(child: Text('No data for selected period', style: Theme.of(context).textTheme.bodyMedium)),
            );
          } else {
            donut = SizedBox(
              height: 220,
              child: PieChart(
                PieChartData(
                  sections: sections,
                  centerSpaceRadius: 50,
                  sectionsSpace: 2,
                  startDegreeOffset: -90,
                ),
                swapAnimationDuration: const Duration(milliseconds: 500),
                swapAnimationCurve: Curves.easeInOut,
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Period selector with prominent display
                Card(
                  color: Colors.blue.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Viewing:', style: TextStyle(fontSize: 14, color: Colors.grey)),
                        const SizedBox(height: 8),
                        Row(children: [
                          Expanded(
                            child: SegmentedButton<Period>(
                              segments: const [
                                ButtonSegment(value: Period.today, label: Text('Today')),
                                ButtonSegment(value: Period.week, label: Text('Week')),
                                ButtonSegment(value: Period.month, label: Text('Month')),
                                ButtonSegment(value: Period.year, label: Text('Year')),
                              ],
                              selected: {_period},
                              onSelectionChanged: (Set<Period> newSelection) {
                                setState(() {
                                  _period = newSelection.first;
                                  _animCtrl.forward(from: 0);
                                });
                              },
                            ),
                          ),
                        ]),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Healthy / Unhealthy tabs
                Row(children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(backgroundColor: _tabController.index == 0 ? Theme.of(context).colorScheme.primaryContainer : null),
                      onPressed: () { _tabController.animateTo(0); _animCtrl.forward(from:0); setState((){}); },
                      child: const Text('Healthy'),
                    ),
                  ),
                  const SizedBox(width:8),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(backgroundColor: _tabController.index == 1 ? Theme.of(context).colorScheme.primaryContainer : null),
                      onPressed: () { _tabController.animateTo(1); _animCtrl.forward(from:0); setState((){}); },
                      child: const Text('Unhealthy'),
                    ),
                  ),
                ]),
                const SizedBox(height:12),

                // Donut with center showing calories and animated transitions
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: Stack(key: ValueKey('${_period.index}-${_tabController.index}'), alignment: Alignment.center, children: [
                    donut,
                    Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(totalCalories.toStringAsFixed(0), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const Text('kcal')
                    ])
                  ]),
                ),
                const SizedBox(height:12),

                // Legends with tooltips
                if (legends.isNotEmpty)
                  Expanded(
                    child: ListView.separated(
                      itemCount: legends.length,
                      separatorBuilder: (_,__) => const Divider(),
                      itemBuilder: (ctx,i) {
                        final w = legends[i];
                        return Padding(padding: const EdgeInsets.symmetric(vertical:6.0), child: Tooltip(message: 'Tap for details', child: w));
                      },
                    ),
                  )
                else
                  const SizedBox.shrink(),
              ],
            ),
          );
        },
      ),
    );
  }
}
