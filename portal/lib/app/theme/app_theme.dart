import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  // ── Общий радиус для всей системы ──
  static const double _radiusField = 10;
  static const double _radiusCard = 16;
  static const double _radiusDialog = 16;

  // ─────────────────────────────────────────────────────────────
  //  LIGHT
  // ─────────────────────────────────────────────────────────────
  static ThemeData get light => _build(const AppColors(false));

  // ─────────────────────────────────────────────────────────────
  //  DARK
  // ─────────────────────────────────────────────────────────────
  static ThemeData get dark => _build(const AppColors(true));

  // ─────────────────────────────────────────────────────────────
  //  Фабрика
  // ─────────────────────────────────────────────────────────────
  static ThemeData _build(AppColors c) {
    final brightness = c.dark ? Brightness.dark : Brightness.light;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: c.accent,
      onPrimary: Colors.white,
      primaryContainer: c.accent.withOpacity(c.dark ? 0.18 : 0.10),
      onPrimaryContainer: c.accent,
      secondary: c.accent,
      onSecondary: Colors.white,
      error: c.danger,
      onError: Colors.white,
      errorContainer: c.dangerSoft,
      onErrorContainer: c.danger,
      surface: c.card,
      onSurface: c.text,
      surfaceContainerHighest: c.cardElevated,
      outline: c.border,
      outlineVariant: c.border,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: c.dark ? Colors.white : const Color(0xFF1D1D1F),
      onInverseSurface: c.dark ? const Color(0xFF1D1D1F) : Colors.white,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: c.bg,
      canvasColor: c.card,
      dividerColor: c.divider,
      splashFactory: InkRipple.splashFactory,
      visualDensity: VisualDensity.standard,
      fontFamily: null, // системный SF/Segoe/Roboto
    );

    final textTheme = _buildTextTheme(base.textTheme, c);

    return base.copyWith(
      textTheme: textTheme,
      primaryTextTheme: textTheme,

      // ── AppBar (если где-то понадобится) ──
      appBarTheme: AppBarTheme(
        backgroundColor: c.bg,
        foregroundColor: c.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: c.text,
          letterSpacing: -0.3,
        ),
        iconTheme: IconThemeData(color: c.text, size: 20),
      ),

      // ── Иконки ──
      iconTheme: IconThemeData(color: c.text, size: 20),
      primaryIconTheme: const IconThemeData(color: Colors.white),

      // ── Карточки ──
      cardTheme: CardThemeData(
        color: c.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radiusCard),
          side: BorderSide(color: c.border),
        ),
      ),

      // ── Разделители ──
      dividerTheme: DividerThemeData(
        color: c.divider,
        thickness: 1,
        space: 1,
      ),

      // ── Поля ввода (для «сырых» TextField без нашей обёртки) ──
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.fieldFill,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        hintStyle: TextStyle(fontSize: 15, color: c.textSecondary),
        labelStyle: TextStyle(fontSize: 14, color: c.textSecondary),
        errorStyle: TextStyle(fontSize: 12, color: c.danger),
        border: _fieldBorder(c.fieldBorder, 1),
        enabledBorder: _fieldBorder(c.fieldBorder, 1),
        focusedBorder: _fieldBorder(c.accent, 1.5),
        errorBorder: _fieldBorder(c.danger, 1),
        focusedErrorBorder: _fieldBorder(c.danger, 1.5),
      ),

      // ── FilledButton (primary) ──
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.accent,
          foregroundColor: Colors.white,
          disabledBackgroundColor: c.accent.withOpacity(0.4),
          disabledForegroundColor: Colors.white70,
          elevation: 0,
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_radiusField),
          ),
        ),
      ),

      // ── TextButton (secondary) ──
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.textSecondary,
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_radiusField),
          ),
        ),
      ),

      // ── OutlinedButton ──
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.text,
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          side: BorderSide(color: c.border),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_radiusField),
          ),
        ),
      ),

      // ── IconButton ──
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: c.text,
          minimumSize: const Size(38, 38),
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_radiusField),
          ),
        ),
      ),

      // ── Чекбоксы / радио / свитчи ──
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.selected)) return c.accent;
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(Colors.white),
        side: BorderSide(color: c.border, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.selected)) return c.accent;
          return c.textSecondary;
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.selected)) return Colors.white;
          return c.card;
        }),
        trackColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.selected)) return c.accent;
          return c.fieldBorder;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),

      // ── Dropdown (для «сырых» DropdownButton) ──
      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStateProperty.all(c.card),
          surfaceTintColor: WidgetStateProperty.all(Colors.transparent),
          elevation: WidgetStateProperty.all(8),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(_radiusField),
              side: BorderSide(color: c.border),
            ),
          ),
        ),
        textStyle: TextStyle(fontSize: 15, color: c.text),
      ),

      // ── Меню / поповеры ──
      popupMenuTheme: PopupMenuThemeData(
        color: c.card,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radiusField),
          side: BorderSide(color: c.border),
        ),
        textStyle: TextStyle(fontSize: 14, color: c.text),
      ),

      // ── Диалоги ──
      dialogTheme: DialogThemeData(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        elevation: 16,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radiusDialog),
        ),
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: c.text,
        ),
        contentTextStyle: TextStyle(
          fontSize: 14,
          height: 1.4,
          color: c.text,
        ),
      ),

      // ── SnackBar ──
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.dark
            ? const Color(0xFF2C2C2E)
            : const Color(0xFF1C1C1E),
        contentTextStyle: const TextStyle(
          fontSize: 14,
          color: Colors.white,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 8,
      ),

      // ── Tooltip ──
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: c.dark
              ? const Color(0xFF2C2C2E)
              : const Color(0xFF1C1C1E),
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(fontSize: 12, color: Colors.white),
        waitDuration: const Duration(milliseconds: 400),
      ),

      // ── Прогресс-индикаторы ──
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.accent,
        linearTrackColor: c.fieldFill,
        circularTrackColor: Colors.transparent,
      ),

      // ── Скроллбар (важно для desktop-стиля) ──
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.hovered) ||
              s.contains(WidgetState.dragged)) {
            return c.dark ? Colors.white24 : Colors.black26;
          }
          return c.dark ? Colors.white10 : Colors.black12;
        }),
        radius: const Radius.circular(6),
        thickness: WidgetStateProperty.all(6),
      ),

      // ── Splash/Highlight без синих ореолов ──
      splashColor: c.accent.withOpacity(0.08),
      highlightColor: c.accent.withOpacity(0.04),
      hoverColor: c.dark
          ? Colors.white.withOpacity(0.04)
          : Colors.black.withOpacity(0.03),
      focusColor: c.accent.withOpacity(0.12),
    );
  }

  // ─────────────────────────────────────────────────────────────
  //  Тексты
  // ─────────────────────────────────────────────────────────────
  static TextTheme _buildTextTheme(TextTheme base, AppColors c) {
    TextStyle t(double size, FontWeight w,
            {double? height, double? letterSpacing, Color? color}) =>
        TextStyle(
          fontSize: size,
          fontWeight: w,
          height: height ?? 1.3,
          letterSpacing: letterSpacing,
          color: color ?? c.text,
        );

    return base.copyWith(
      // Большой заголовок экрана («Новая заявка», «Заявки»)
      displaySmall: t(34, FontWeight.w700, letterSpacing: -0.5),
      headlineMedium: t(28, FontWeight.w700, letterSpacing: -0.4),
      headlineSmall: t(22, FontWeight.w700, letterSpacing: -0.3),

      // Заголовки секций / карточек
      titleLarge: t(18, FontWeight.w600),
      titleMedium: t(15, FontWeight.w600),
      titleSmall: t(13, FontWeight.w600, letterSpacing: 0.1),

      // Основной текст
      bodyLarge: t(15, FontWeight.w400, height: 1.45),
      bodyMedium: t(14, FontWeight.w400, height: 1.45),
      bodySmall: t(12, FontWeight.w400, height: 1.4),

      // Метки
      labelLarge: t(14, FontWeight.w600),
      labelMedium: t(13, FontWeight.w500),
      labelSmall: t(12, FontWeight.w500, letterSpacing: 0.3),
    );
  }

  // ─────────────────────────────────────────────────────────────
  //  Хелпер рамки поля
  // ─────────────────────────────────────────────────────────────
  static OutlineInputBorder _fieldBorder(Color color, double width) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radiusField),
        borderSide: BorderSide(color: color, width: width),
      );
}