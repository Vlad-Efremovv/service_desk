import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  /// Фабрика для преобразования ошибок Dio в наши внутренние
  factory ApiException.fromDio(DioException e) {
    final code = e.response?.statusCode;
    
    if (code != null) {
      // Можно вытащить сообщение от бэкенда, если он его присылает
      final backendMsg = e.response?.data is Map 
          ? e.response?.data['message'] 
          : null;
      return ApiException(
        backendMsg?.toString() ?? 'Ошибка сервера ($code)',
        statusCode: code,
      );
    }

    // Обработка сетевых ошибок
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => 
        const ApiException('Превышено время ожидания. Проверьте интернет.'),
      DioExceptionType.connectionError => 
        const ApiException('Не удалось подключиться к серверу.'),
      _ => ApiException(e.message ?? 'Неизвестная сетевая ошибка'),
    };
  }

  @override
  String toString() => message;
}