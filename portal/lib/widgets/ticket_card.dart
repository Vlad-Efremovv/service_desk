import 'package:flutter/material.dart';
import '../models/ticket.dart';
import 'status_chip.dart';

class TicketCard extends StatelessWidget {
  final Ticket ticket;
  final VoidCallback onTap;
  const TicketCard({super.key, required this.ticket, required this.onTap});

  Color get _urgencyColor => switch (ticket.urgency) {
        'high' => const Color(0xFFE53935),
        'low' => const Color(0xFF8E8E93),
        _ => const Color(0xFFF59E0B),
      };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E1E20) : Colors.white;
    final border = isDark ? const Color(0xFF2E2E30) : const Color(0xFFE5E5EA);
    final subtle =
        isDark ? const Color(0xFF8E8E93) : const Color(0xFF6E6E73);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.25 : 0.03),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Верхняя строка: ID + автор + статус
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF2A2A2C)
                            : const Color(0xFFF2F2F7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '#${ticket.id}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: subtle,
                          fontFeatures: const [
                            FontFeature.tabularFigures()
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        ticket.author,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? Colors.white
                              : const Color(0xFF1D1D1F),
                        ),
                      ),
                    ),
                    StatusChip(ticket.status),
                  ],
                ),
                const SizedBox(height: 12),
                // Вторая строка: мета-информация
                Row(
                  children: [
                    _MetaItem(
                      icon: Icons.meeting_room_outlined,
                      text: 'Каб. ${ticket.cabinet}',
                      subtle: subtle,
                    ),
                    const SizedBox(width: 14),
                    _MetaItem(
                      icon: Icons.category_outlined,
                      text: ticket.categoryLabel,
                      subtle: subtle,
                    ),
                    const Spacer(),
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: _urgencyColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      ticket.urgencyLabel,
                      style: TextStyle(fontSize: 12, color: subtle),
                    ),
                  ],
                ),
                if (ticket.assignee != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.person_outline,
                          size: 14, color: subtle),
                      const SizedBox(width: 6),
                      Text(
                        'Исполнитель: ${ticket.assignee}',
                        style: TextStyle(fontSize: 12, color: subtle),
                      ),
                    ],
                  ),
                ],
                if (ticket.createdAt != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.schedule, size: 13, color: subtle),
                      const SizedBox(width: 6),
                      Text(
                        _formatDate(ticket.createdAt!),
                        style: TextStyle(fontSize: 11, color: subtle),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.day)}.${two(dt.month)}.${dt.year} '
        '${two(dt.hour)}:${two(dt.minute)}';
  }
}

class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color subtle;
  const _MetaItem({
    required this.icon,
    required this.text,
    required this.subtle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: subtle),
        const SizedBox(width: 5),
        Text(text, style: TextStyle(fontSize: 13, color: subtle)),
      ],
    );
  }
}