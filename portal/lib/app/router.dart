import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:portal/features/inventory/presentation/screens/inventory_screen.dart';
import '../features/home/presentation/screens/hub_screen.dart'; // Меню админа
import '../features/tickets/presentation/screens/create_ticket_screen.dart';
import '../features/tickets/presentation/screens/tickets_list_screen.dart';
import '../features/tickets/presentation/screens/ticket_detail_screen.dart';

GoRouter createRouter() {
  return GoRouter(
    initialLocation: '/', // Стартуем с формы создания заявки (для сотрудников)
    routes: [
      // 1. Портал сотрудника (Создание заявки)
      GoRoute(
        path: '/',
        builder: (_, __) => const CreateTicketScreen(),
      ),

      // 2. Админка: Главное меню (Хаб)
      GoRoute(
        path: '/admin',
        builder: (_, __) => const HubScreen(),
      ),

      // 3. Админка: Список заявок
      GoRoute(
        path: '/admin/tickets',
        builder: (_, __) => const TicketsListScreen(),
        routes: [
          GoRoute(
            path: 'ticket/:id',
            builder: (_, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '');
              if (id == null) {
                return const Scaffold(body: Center(child: Text('Неверный ID заявки')));
              }
              return TicketDetailScreen(ticketId: id);
            },
          ),
        ],
      ),

      // 4. Админка: Инвентаризация
      GoRoute(
        path: '/admin/inventory',
        builder: (context, state) => const InventoryScreen(),
      ),
    ],
  );
}