import 'package:flutter/material.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class PortalApp extends StatelessWidget {
  const PortalApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Используем роутер, который мы вынесли в отдельный файл router.dart
    final router = createRouter();

    return MaterialApp.router(
      title: 'Service Desk',
      debugShowCheckedModeBanner: false,
      
      // Подключаем наши темы
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system, // Автоматически подхватывает тему ОС
      
      // Конфигурация роутера
      routerConfig: router,
    );
  }
}