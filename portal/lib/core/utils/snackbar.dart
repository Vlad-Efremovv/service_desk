import 'package:flutter/material.dart';

void showAppSnackBar(
  BuildContext context, 
  String text, {
  required bool success,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(24),
        width: 360, // Ограничиваем ширину для десктопа
        backgroundColor: success 
            ? const Color(0xFF1C1C1E) // Темный для успеха
            : const Color(0xFFB3261E), // Красный для ошибки
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
}