import 'package:flutter/material.dart';
import 'package:portal/app/theme/theme_controller.dart';
import 'package:portal/core/widgets/icon_button_square.dart';

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    // Слушаем текущую тему, чтобы менять иконку (солнце/луна)
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.instance.themeMode,
      builder: (context, mode, _) {
        final icon = switch (mode) {
          ThemeMode.light => Icons.dark_mode_outlined,  // Если светлая, предлагаем темную
          ThemeMode.dark => Icons.light_mode_outlined,  // Если темная, предлагаем светлую
          ThemeMode.system => Icons.brightness_auto_outlined, // Системная
        };

        return IconButtonSquare(
          icon: icon,
          tooltip: 'Сменить тему',
          onTap: () => ThemeController.instance.toggle(),
        );
      },
    );
  }
}