import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/ticket.dart';
import 'status_chip.dart';

class TicketCard extends StatelessWidget {
  final Ticket ticket;
  final VoidCallback onTap;
  const TicketCard({super.key, required this.ticket, required this.onTap});

  Color _urgencyColor(AppColors c) => switch (ticket.urgency) {
        TicketUrgency.high => c.urgencyHigh,
        TicketUrgency.low => c.urgencyLow,
        _ => c.urgencyNormal,
      };

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(c.dark ? 0.25 : 0.03), blurRadius: 12, offset: const Offset(0, 2))],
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
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: c.badgeBg, borderRadius: BorderRadius.circular(6)),
                      child: Text('#${ticket.id}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.textSecondary)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(ticket.author, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.text)),
                    ),
                    StatusChip(ticket.status),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _MetaItem(icon: Icons.meeting_room_outlined, text: 'Каб. ${ticket.cabinet}', c: c),
                    const SizedBox(width: 14),
                    _MetaItem(icon: Icons.category_outlined, text: ticket.category.label, c: c),
                    const Spacer(),
                    Container(width: 7, height: 7, decoration: BoxDecoration(color: _urgencyColor(c), shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Text(ticket.urgency.label, style: TextStyle(fontSize: 12, color: c.textSecondary)),
                  ],
                ),
                if (ticket.assignee != null) ...[
                  const SizedBox(height: 10),
                  Row(children: [
                    Icon(Icons.person_outline, size: 14, color: c.textSecondary),
                    const SizedBox(width: 6),
                    Text('Исполнитель: ${ticket.assignee}', style: TextStyle(fontSize: 12, color: c.textSecondary)),
                  ]),
                ],
                if (ticket.createdAt != null) ...[
                  const SizedBox(height: 6),
                  Row(children: [
                    Icon(Icons.schedule, size: 13, color: c.textSecondary),
                    const SizedBox(width: 6),
                    Text(DateFormatter.formatDateTime(ticket.createdAt!), style: TextStyle(fontSize: 11, color: c.textSecondary)),
                  ]),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final AppColors c;
  const _MetaItem({required this.icon, required this.text, required this.c});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: c.textSecondary),
        const SizedBox(width: 5),
        Text(text, style: TextStyle(fontSize: 13, color: c.textSecondary)),
      ],
    );
  }
}