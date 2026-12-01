import 'package:flutter/material.dart';

class ThemeController {
  // Синглтон, чтобы иметь доступ из любого места
  static final ThemeController instance = ThemeController._();
  ThemeController._();

  // Храним текущий режим. По умолчанию — как в системе.
  final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.system);

  // Метод для переключения (Светлая -> Темная -> Системная)
  void toggle() {
    themeMode.value = switch (themeMode.value) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
  }
}