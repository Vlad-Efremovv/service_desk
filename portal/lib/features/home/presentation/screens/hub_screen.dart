import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:portal/app/theme/app_colors.dart';
import 'package:portal/core/widgets/theme_toggle_button.dart';

class HubScreen extends StatelessWidget {
  const HubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;

    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        title: Text('Панель управления', style: TextStyle(fontWeight: FontWeight.bold, color: c.text)),
        backgroundColor: c.bg,
        elevation: 0,
        centerTitle: true,
        leading: const ThemeToggleButton(),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildCard(
                  context: context,
                  title: 'Заявки',
                  subtitle: 'Просмотр и управление заявками',
                  icon: Icons.dashboard_outlined,
                  // Переходим в список заявок
                  onTap: () => context.go('/admin/tickets'),
                ),
                const SizedBox(height: 24),
                _buildCard(
                  context: context,
                  title: 'Инвентаризация',
                  subtitle: 'Учет оборудования',
                  icon: Icons.inventory_2_outlined,
                  // Переходим в инвентаризацию
                  onTap: () => context.go('/admin/inventory'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final c = context.appColors;

    return Card(
      elevation: 2,
      color: c.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
          child: Row(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: c.bg,
                child: Icon(icon, size: 40, color: c.text),
              ),
              const SizedBox(width: 32),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: c.text)),
                    const SizedBox(height: 8),
                    Text(subtitle, style: TextStyle(fontSize: 16, color: c.textSecondary)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 24, color: c.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}