import 'package:flutter/material.dart';
import '../models/ticket.dart';

class FilterBar extends StatelessWidget {
  final TicketStatus? selected;
  final ValueChanged<TicketStatus?> onChanged;
  final String sortOrder;
  final ValueChanged<String> onSortChanged;

  const FilterBar({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.sortOrder,
    required this.onSortChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtle =
        isDark ? const Color(0xFF8E8E93) : const Color(0xFF6E6E73);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        children: [
          // Сегмент-контрол: «Все / Открытые / В работе / Закрытые»
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF262628)
                      : const Color(0xFFEDEDF0),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    _Segment(
                      label: 'Все',
                      active: selected == null,
                      onTap: () => onChanged(null),
                    ),
                    _Segment(
                      label: 'Открытые',
                      active: selected == TicketStatus.open,
                      onTap: () => onChanged(TicketStatus.open),
                    ),
                    _Segment(
                      label: 'В работе',
                      active: selected == TicketStatus.inProgress,
                      onTap: () => onChanged(TicketStatus.inProgress),
                    ),
                    _Segment(
                      label: 'Закрытые',
                      active: selected == TicketStatus.closed,
                      onTap: () => onChanged(TicketStatus.closed),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Селектор сортировки
          Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF262628) : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF353537)
                    : const Color(0xFFE5E5EA),
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: sortOrder,
                borderRadius: BorderRadius.circular(10),
                icon: Icon(Icons.keyboard_arrow_down_rounded,
                    size: 18, color: subtle),
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.white : const Color(0xFF1D1D1F),
                ),
                items: const [
                  DropdownMenuItem(
                      value: 'new_first', child: Text('Сначала новые')),
                  DropdownMenuItem(
                      value: 'old_first', child: Text('Сначала старые')),
                  DropdownMenuItem(
                      value: 'urgency', child: Text('По срочности')),
                ],
                onChanged: (v) => v != null ? onSortChanged(v) : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _Segment({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? (isDark ? const Color(0xFF3A3A3C) : Colors.white)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            color: active
                ? (isDark ? Colors.white : const Color(0xFF1D1D1F))
                : (isDark
                    ? const Color(0xFF8E8E93)
                    : const Color(0xFF6E6E73)),
          ),
        ),
      ),
    );
  }
}