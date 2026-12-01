import 'package:dio/dio.dart';

class ApiClient {
  // Для локальной разработки.
  // Если запускаешь на реальном устройстве/эмуляторе Android, 
  // замени localhost на 10.0.2.2
  static const String baseUrl = 'http://localhost:8080';

  static Dio create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Сюда позже можно добавить Interceptor для логирования
    // или добавления JWT-токена в заголовки
    return dio;
  }
}