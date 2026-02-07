import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yuka_clone/additive_detail_repository.dart';

class AdditiveDetailModal extends StatefulWidget {
  final String code;
  final String? displayName;
  const AdditiveDetailModal({required this.code, this.displayName, super.key});

  @override
  State<AdditiveDetailModal> createState() => _AdditiveDetailModalState();
}

class _AdditiveDetailModalState extends State<AdditiveDetailModal> {
  late Future<AdditiveDetail?> _detailFuture;
  final _repo = AdditiveDetailRepository();

  @override
  void initState() {
    super.initState();
    _detailFuture = _repo.getAdditiveDetail(widget.code, displayName: widget.displayName);
  }

  Future<void> _launchUrl(String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AdditiveDetail?>(
      future: _detailFuture,
      builder: (ctx, snapshot) {
        final hasError = snapshot.hasError;
        final isLoading = snapshot.connectionState == ConnectionState.waiting;
        final detail = snapshot.data;
        final hasData = detail != null;

        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('Additive Details', style: Theme.of(ctx).textTheme.titleLarge),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(ctx).pop()),
                  ]),
                  const SizedBox(height: 12),
                  if (isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24.0),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (hasError || !hasData)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(widget.displayName ?? widget.code, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(widget.code.toUpperCase(), style: const TextStyle(color: Colors.grey)),
                              const SizedBox(height: 12),
                              const Text('No detailed information available yet.', style: TextStyle(color: Colors.grey)),
                            ],
                          ),
                        ),
                      ),
                    )
                  else ...[
                    // Code and Name
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                              Text(detail.code.toUpperCase(), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey)),
                              if (detail.nameEn != null) ...[
                                const SizedBox(height: 4),
                                Text(detail.nameEn!, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              ],
                              if (detail.rating != null) ...[
                                const SizedBox(height: 8),
                                Row(children: [
                                  const Text('Rating:'),
                                  const SizedBox(width: 8),
                                  Chip(label: Text(detail.rating!.toString()), backgroundColor: Colors.orange.shade100),
                                ])
                              ]
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Category
                    if (detail.category != null) ...[
                      Card(
                        child: ListTile(
                          title: const Text('Category'),
                          subtitle: Text(detail.category!),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],

                    // Description
                    if (detail.descriptionEn != null) ...[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Description', style: TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              Text(detail.descriptionEn!, style: Theme.of(ctx).textTheme.bodyMedium),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],

                    // Risk Level
                    if (detail.riskLevel != null) ...[
                      Card(
                        color: _riskColor(detail.riskLevel!),
                        child: ListTile(
                          title: const Text('Risk Level'),
                          subtitle: Text(detail.riskLevel!),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],

                    // Vegan / Vegetarian
                    if (detail.isVegan != null || detail.isVegetarian != null) ...[
                      Wrap(
                        spacing: 8,
                        children: [
                          if (detail.isVegan == true)
                            Chip(label: const Text('Vegan'), backgroundColor: Colors.green.shade100),
                          if (detail.isVegetarian == true)
                            Chip(label: const Text('Vegetarian'), backgroundColor: Colors.green.shade100),
                          if (detail.isVegan == false)
                            Chip(label: const Text('Not Vegan'), backgroundColor: Colors.red.shade100),
                          if (detail.isVegetarian == false)
                            Chip(label: const Text('Not Vegetarian'), backgroundColor: Colors.red.shade100),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Learn More Links
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.open_in_new),
                            label: const Text('Open Food Facts'),
                            onPressed: () => _launchUrl('https://world.openfoodfacts.org/additive/en:${widget.code}'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.open_in_new),
                            label: const Text('Wikipedia'),
                            onPressed: () => _launchUrl('https://en.wikipedia.org/wiki/E_number'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Color _riskColor(String riskLevel) {
    final lower = riskLevel.toLowerCase();
    if (lower.contains('high') || lower.contains('unsafe')) return Colors.red.shade100;
    if (lower.contains('medium')) return Colors.orange.shade100;
    return Colors.green.shade100;
  }
}
