import 'package:flutter/material.dart';
import '../models/ticket.dart';

class StatusChip extends StatelessWidget {
  final TicketStatus status;
  const StatusChip(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (bg, fg) = switch (status) {
      TicketStatus.open => (
          isDark ? const Color(0xFF3A2A10) : const Color(0xFFFFF4E0),
          isDark ? const Color(0xFFFFB74D) : const Color(0xFFB26A00),
        ),
      TicketStatus.inProgress => (
          isDark ? const Color(0xFF102A3A) : const Color(0xFFE5F1FF),
          isDark ? const Color(0xFF64B5F6) : const Color(0xFF0A6FC2),
        ),
      TicketStatus.closed => (
          isDark ? const Color(0xFF10301A) : const Color(0xFFE5F7EA),
          isDark ? const Color(0xFF81C784) : const Color(0xFF1E7B34),
        ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.w600,
          fontSize: 12,
          letterSpacing: 0.1,
        ),
      ),
    );
  }
}