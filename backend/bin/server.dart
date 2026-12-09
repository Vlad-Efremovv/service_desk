import 'dart:io';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_static/shelf_static.dart';
import 'package:backend/db/database.dart';
import 'package:backend/api/routes.dart';

void main() async {
  // --- ДОБАВЛЕНО: Создаем папку для загрузок при старте ---
  final uploadsDir = Directory('uploads');
  if (!await uploadsDir.exists()) {
    await uploadsDir.create();
  }
  // ----------------------------------------------------

  final db = openDatabase();
  final router = buildRouter(db);

  // 1. Обработчик для статики
  final staticHandler = createStaticHandler(
    '../portal/build/web',
    defaultDocument: 'index.html',
  );

  // 2. SPA Fallback
  Future<Response> spaFallbackHandler(Request request) async {
    final file = File('../portal/build/web/index.html');
    if (await file.exists()) {
      final content = await file.readAsString();
      return Response.ok(
        content,
        headers: {'content-type': 'text/html; charset=utf-8'},
      );
    }
    return Response.notFound('index.html не найден. Убедись, что выполнил flutter build web');
  }

  // 3. Привязываем статику к роутеру
  router.mount('/', staticHandler);

  // 4. Собираем всё вместе
  final handler = Pipeline()
      .addMiddleware(logRequests())
      .addHandler(
        Cascade()
            .add(router.call)            // 1. Пробуем API и статику
            .add(spaFallbackHandler)     // 2. Если 404 — отдаём index.html
            .handler,
      );

  final server = await io.serve(handler, InternetAddress.anyIPv4, 8080);
  print('Сервер запущен: http://localhost:${server.port}');
  print('Портал:  http://localhost:${server.port}/');
  print('Админка: http://localhost:${server.port}/admin');
}