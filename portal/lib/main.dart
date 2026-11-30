import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'screens/create_ticket_screen.dart';
import 'screens/tickets_list_screen.dart';
import 'screens/ticket_detail_screen.dart';

void main() {
  usePathUrlStrategy();
  runApp(const PortalApp());
}

class PortalApp extends StatelessWidget {
  const PortalApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Создаем роутер ВНУТРИ build
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          name: 'home',
          builder: (context, state) => const CreateTicketScreen(),
        ),
        GoRoute(
          path: '/admin',
          name: 'admin',
          builder: (context, state) => const TicketsListScreen(),
          routes: [
            GoRoute(
              path: 'ticket/:id',
              name: 'admin-ticket',
              builder: (context, state) {
                final id = int.tryParse(state.pathParameters['id'] ?? '');
                if (id == null) {
                  return const Scaffold(body: Center(child: Text('Неверный ID заявки')));
                }
                return TicketDetailScreen(ticketId: id);
              },
            ),
          ],
        ),
      ],
    );

    return MaterialApp.router(
      title: 'Service Desk',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      routerConfig: router,
    );
  }
}