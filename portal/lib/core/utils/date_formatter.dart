class DateFormatter {
  DateFormatter._(); // Приватный конструктор, чтобы нельзя было создать экземпляр

  /// Формат: 25.10.2023 14:30
  static String formatDateTime(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.day)}.${two(dt.month)}.${dt.year} '
        '${two(dt.hour)}:${two(dt.minute)}';
  }

  /// Формат: 25.10.2023
  static String formatDate(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.day)}.${two(dt.month)}.${dt.year}';
  }
}