import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/ticket.dart';

class StatusChip extends StatelessWidget {
  final TicketStatus status;
  const StatusChip(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final (bg, fg) = switch (status) {
      TicketStatus.open => c.statusOpen,
      TicketStatus.inProgress => c.statusInProgress,
      TicketStatus.closed => c.statusClosed,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(
        status.label,
        style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 12, letterSpacing: 0.1),
      ),
    );
  }
}