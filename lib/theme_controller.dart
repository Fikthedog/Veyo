import 'package:flutter/material.dart';

class ThemeController {
  ThemeController._private();
  static final ThemeController instance = ThemeController._private();

  final ValueNotifier<ThemeMode> mode = ValueNotifier(ThemeMode.light);
}
