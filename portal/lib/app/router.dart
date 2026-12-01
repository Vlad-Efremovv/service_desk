// lib/app/router.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/tickets/presentation/screens/create_ticket_screen.dart';
import '../features/tickets/presentation/screens/tickets_list_screen.dart';
import '../features/tickets/presentation/screens/ticket_detail_screen.dart';

GoRouter createRouter() {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => const CreateTicketScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (_, __) => const TicketsListScreen(),
        routes: [
          GoRoute(
            path: 'ticket/:id',
            builder: (_, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '');
              if (id == null) {
                return const Scaffold(
                  body: Center(child: Text('Неверный ID заявки')),
                );
              }
              return TicketDetailScreen(ticketId: id);
            },
          ),
        ],
      ),
    ],
  );
}