import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../domain/entities/ticket.dart';
import '../../domain/usecases/filter_sort_tickets.dart';

class FilterBar extends StatelessWidget {
  final TicketStatus? selected;
  final ValueChanged<TicketStatus?> onChanged;
  final TicketSortOrder sortOrder;
  final ValueChanged<TicketSortOrder> onSortChanged;

  const FilterBar({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.sortOrder,
    required this.onSortChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(color: c.segmentedBg, borderRadius: BorderRadius.circular(10)),
                child: Row(
                  children: [
                    _Segment(label: 'Все', active: selected == null, onTap: () => onChanged(null), c: c),
                    _Segment(label: 'Открытые', active: selected == TicketStatus.open, onTap: () => onChanged(TicketStatus.open), c: c),
                    _Segment(label: 'В работе', active: selected == TicketStatus.inProgress, onTap: () => onChanged(TicketStatus.inProgress), c: c),
                    _Segment(label: 'Закрытые', active: selected == TicketStatus.closed, onTap: () => onChanged(TicketStatus.closed), c: c),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: c.border),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<TicketSortOrder>(
                value: sortOrder,
                borderRadius: BorderRadius.circular(10),
                icon: Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: c.textSecondary),
                style: TextStyle(fontSize: 13, color: c.text),
                items: TicketSortOrder.values.map((s) => DropdownMenuItem(value: s, child: Text(s.label))).toList(),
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
  final AppColors c;
  const _Segment({required this.label, required this.active, required this.onTap, required this.c});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active ? c.segmentedActive : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: active ? [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 4, offset: const Offset(0, 1))] : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            color: active ? c.text : c.textSecondary,
          ),
        ),
      ),
    );
  }
}