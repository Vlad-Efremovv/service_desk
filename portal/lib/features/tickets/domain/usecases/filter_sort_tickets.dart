import '../entities/ticket.dart';

enum TicketSortOrder {
  newFirst, oldFirst, urgency;

  String get label => switch (this) {
        TicketSortOrder.newFirst => 'Сначала новые',
        TicketSortOrder.oldFirst => 'Сначала старые',
        TicketSortOrder.urgency => 'По срочности',
      };
}

class FilterSortTickets {
  const FilterSortTickets();

  List<Ticket> call({
    required List<Ticket> input,
    TicketStatus? status,
    String search = '',
    TicketSortOrder sort = TicketSortOrder.newFirst,
  }) {
    final q = search.toLowerCase().trim();
    
    // 1. Фильтрация
    final list = input.where((t) {
      if (status != null && t.status != status) return false;
      if (q.isEmpty) return true;
      return t.author.toLowerCase().contains(q) ||
          t.cabinet.toLowerCase().contains(q) ||
          t.id.toString().contains(q);
    }).toList();

    // 2. Сортировка
    list.sort((a, b) {
      switch (sort) {
        case TicketSortOrder.urgency:
          return a.urgency.weight.compareTo(b.urgency.weight);
        case TicketSortOrder.oldFirst:
          return (a.createdAt ?? DateTime(2000))
              .compareTo(b.createdAt ?? DateTime(2000));
        case TicketSortOrder.newFirst:
          final ad = a.createdAt, bd = b.createdAt;
          if (ad != null && bd != null) return bd.compareTo(ad);
          return b.id.compareTo(a.id);
      }
    });
    
    return list;
  }
}