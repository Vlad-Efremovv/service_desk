import 'package:flutter/material.dart';

class AppColors {
  final bool dark;
  const AppColors(this.dark);

  // ── Фоны ──
  Color get bg => dark ? const Color(0xFF161618) : const Color(0xFFF5F5F7);
  Color get card => dark ? const Color(0xFF1E1E20) : Colors.white;
  Color get cardElevated => dark ? const Color(0xFF232325) : Colors.white;

  // ── Рамки ──
  Color get border => dark ? const Color(0xFF2E2E30) : const Color(0xFFE5E5EA);
  Color get divider => dark ? const Color(0xFF2E2E30) : const Color(0xFFE5E5EA);

  // ── Поля ввода ──
  Color get fieldFill => dark ? const Color(0xFF262628) : const Color(0xFFF5F5F7);
  Color get fieldBorder =>
      dark ? const Color(0xFF353537) : const Color(0xFFE5E5EA);

  // ── Текст ──
  Color get text => dark ? Colors.white : const Color(0xFF1D1D1F);
  Color get textSecondary =>
      dark ? const Color(0xFF8E8E93) : const Color(0xFF6E6E73);

  // ── Акценты ──
  Color get accent => const Color(0xFF007AFF);
  Color get accentPressed => const Color(0xFF0062CC);
  Color get danger => const Color(0xFFB3261E);
  Color get dangerSoft => dark ? const Color(0xFF3A1414) : const Color(0xFFFDECEA);
  Color get success => dark ? const Color(0xFF81C784) : const Color(0xFF1E7B34);

  // ── Сегмент-контрол / бейджи ──
  Color get segmentedBg =>
      dark ? const Color(0xFF262628) : const Color(0xFFEDEDF0);
  Color get segmentedActive =>
      dark ? const Color(0xFF3A3A3C) : Colors.white;
  Color get badgeBg =>
      dark ? const Color(0xFF2A2A2C) : const Color(0xFFF2F2F7);

  // ── Статусы (фон/текст) ──
  (Color, Color) get statusOpen => (
        dark ? const Color(0xFF3A2A10) : const Color(0xFFFFF4E0),
        dark ? const Color(0xFFFFB74D) : const Color(0xFFB26A00),
      );
  (Color, Color) get statusInProgress => (
        dark ? const Color(0xFF102A3A) : const Color(0xFFE5F1FF),
        dark ? const Color(0xFF64B5F6) : const Color(0xFF0A6FC2),
      );
  (Color, Color) get statusClosed => (
        dark ? const Color(0xFF10301A) : const Color(0xFFE5F7EA),
        dark ? const Color(0xFF81C784) : const Color(0xFF1E7B34),
      );

  // ── Срочность (цвет точки) ──
  Color get urgencyHigh => const Color(0xFFE53935);
  Color get urgencyNormal => const Color(0xFFF59E0B);
  Color get urgencyLow => const Color(0xFF8E8E93);
}

extension AppColorsX on BuildContext {
  AppColors get appColors =>
      AppColors(Theme.of(this).brightness == Brightness.dark);
}