enum TicketStatus {
  open, inProgress, closed;

  static TicketStatus fromApi(String v) {
    switch (v) {
      case 'in_progress': return TicketStatus.inProgress;
      case 'closed': return TicketStatus.closed;
      default: return TicketStatus.open;
    }
  }

  String get api => switch (this) {
    TicketStatus.open => 'open',
    TicketStatus.inProgress => 'in_progress',
    TicketStatus.closed => 'closed',
  };

  String get label => switch (this) {
    TicketStatus.open => 'Открыта',
    TicketStatus.inProgress => 'В работе',
    TicketStatus.closed => 'Закрыта',
  };
}

class Ticket {
  final int id;
  final String author;
  final String cabinet;
  final String category;   // pc | email | access | other
  final String urgency;    // low | normal | high
  final TicketStatus status;
  final String? assignee;
  final String? description;   // если бэкенд добавит
  final DateTime? createdAt;   // если бэкенд добавит

  Ticket({
    required this.id,
    required this.author,
    required this.cabinet,
    required this.category,
    required this.urgency,
    required this.status,
    this.assignee,
    this.description,
    this.createdAt,
  });

  factory Ticket.fromJson(Map<String, dynamic> j) {
    return Ticket(
      id: j['id'] as int,
      author: j['author'] ?? '',
      cabinet: (j['cabinet'] ?? '').toString(),
      category: j['category'] ?? 'other',
      urgency: j['urgency'] ?? 'normal',
      status: TicketStatus.fromApi(j['status'] ?? 'open'),
      assignee: j['assignee'],
      description: j['description'],
      createdAt: j['created_at'] != null
          ? DateTime.tryParse(j['created_at'])
          : null,
    );
  }

  String get categoryLabel => switch (category) {
    'pc' => 'Компьютер',
    'email' => 'Почта',
    'access' => 'Доступ',
    _ => 'Другое',
  };

  String get urgencyLabel => switch (urgency) {
    'high' => 'Высокая',
    'low' => 'Низкая',
    _ => 'Обычная',
  };
}