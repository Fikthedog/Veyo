import 'package:flutter/material.dart';
import 'dart:async';
import 'package:yuka_clone/services/food_preferences_matcher.dart';

/// A non-blocking, auto-dismissing warning banner for food preference conflicts.
class FoodWarningBanner extends StatefulWidget {
  final List<PreferenceWarning> warnings;
  final Duration displayDuration;

  const FoodWarningBanner({
    required this.warnings,
    this.displayDuration = const Duration(seconds: 5),
    super.key,
  });

  @override
  State<FoodWarningBanner> createState() => _FoodWarningBannerState();
}

class _FoodWarningBannerState extends State<FoodWarningBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  Timer? _dismissTimer;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _startDisplayTimer();
  }

  @override
  void didUpdateWidget(FoodWarningBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.warnings != widget.warnings) {
      _currentIndex = 0;
      _startDisplayTimer();
    }
  }

  void _startDisplayTimer() {
    _dismissTimer?.cancel();
    _controller.forward(from: 0.0);
    _dismissTimer = Timer(widget.displayDuration, () {
      if (mounted) {
        _controller.reverse();
      }
    });
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _showNext() {
    if (_currentIndex < widget.warnings.length - 1) {
      setState(() => _currentIndex++);
      _startDisplayTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.warnings.isEmpty) return const SizedBox.shrink();

    final warning = widget.warnings[_currentIndex];

    return ScaleTransition(
      scale: Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOut),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Card(
          color: Colors.orange.shade50,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.warning_amber, color: Colors.orangeAccent),
                          const SizedBox(width: 8),
                          Text(
                            warning.preference,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        warning.message,
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (widget.warnings.length > 1)
                  IconButton(
                    icon: const Icon(Icons.arrow_forward),
                    tooltip: 'Next warning',
                    onPressed: _showNext,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
