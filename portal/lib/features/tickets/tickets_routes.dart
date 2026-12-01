import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'presentation/screens/create_ticket_screen.dart';
import 'presentation/screens/ticket_detail_screen.dart';
import 'presentation/screens/tickets_list_screen.dart';

/// Маршруты фичи "Заявки".
/// 
/// Экспортирует список путей, которые будут добавлены в общий GoRouter.
final List<RouteBase> ticketRoutes = [
  // 1. Создание заявки (Главная страница)
  GoRoute(
    path: '/',
    name: 'create-ticket',
    builder: (context, state) => const CreateTicketScreen(),
  ),

  // 2. Список заявок (Админка)
  GoRoute(
    path: '/admin',
    name: 'admin-tickets',
    builder: (context, state) => const TicketsListScreen(),
    routes: [
      // 3. Детали заявки (Вложенный маршрут)
      GoRoute(
        path: 'ticket/:id',
        name: 'ticket-detail',
        builder: (context, state) {
          final idString = state.pathParameters['id'];
          final id = int.tryParse(idString ?? '');

          if (id == null) {
            // Фолбэк, если в URL передали не число
            return const Scaffold(
              body: Center(
                child: Text('Ошибка: Неверный ID заявки'),
              ),
            );
          }

          return TicketDetailScreen(ticketId: id);
        },
      ),
    ],
  ),
];