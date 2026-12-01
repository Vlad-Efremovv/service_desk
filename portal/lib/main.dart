import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';

import 'app/di/injection.dart';
import 'app/router.dart';
import 'app/theme/app_theme.dart';
import 'app/theme/theme_controller.dart';

void main() async {
  // 1. Инициализация биндингов
  WidgetsFlutterBinding.ensureInitialized();
  
  // 2. Красивые URL для Web
  usePathUrlStrategy();
  
  // 3. Инициализация DI (GetIt)
  await initInjection();
  
  // 4. Запуск
  runApp(const PortalApp());
}

class PortalApp extends StatefulWidget {
  const PortalApp({super.key});

  @override
  State<PortalApp> createState() => _PortalAppState();
}

class _PortalAppState extends State<PortalApp> {
  // Создаем роутер один раз, чтобы не сбрасывалась навигация при смене темы
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createRouter();
  }

  @override
  Widget build(BuildContext context) {
    // Слушаем изменения темы из нашего контроллера
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.instance.themeMode,
      builder: (context, currentMode, _) {
        return MaterialApp.router(
          title: 'Service Desk',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: currentMode, // <-- Значение из контроллера (system/light/dark)
          routerConfig: _router,  // <-- Передаем сохраненный роутер
        );
      },
    );
  }
}