import 'package:equatable/equatable.dart';

enum TicketStatus {
  open, inProgress, closed;

  static TicketStatus fromApi(String? v) => switch (v) {
        'in_progress' => TicketStatus.inProgress,
        'closed' => TicketStatus.closed,
        _ => TicketStatus.open,
      };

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

enum TicketCategory {
  pc, email, access, other;

  static TicketCategory fromApi(String? v) => switch (v) {
        'pc' => TicketCategory.pc,
        'email' => TicketCategory.email,
        'access' => TicketCategory.access,
        _ => TicketCategory.other,
      };

  String get api => name;

  String get label => switch (this) {
        TicketCategory.pc => 'Компьютер',
        TicketCategory.email => 'Почта',
        TicketCategory.access => 'Доступ',
        TicketCategory.other => 'Другое',
      };
}

enum TicketUrgency {
  low, normal, high;

  static TicketUrgency fromApi(String? v) => switch (v) {
        'high' => TicketUrgency.high,
        'low' => TicketUrgency.low,
        _ => TicketUrgency.normal,
      };

  String get api => name;

  String get label => switch (this) {
        TicketUrgency.high => 'Высокая',
        TicketUrgency.normal => 'Обычная',
        TicketUrgency.low => 'Низкая',
      };

  /// Вес для сортировки (чем меньше, тем выше в списке)
  int get weight => switch (this) {
        TicketUrgency.high => 0,
        TicketUrgency.normal => 1,
        TicketUrgency.low => 2,
      };
}

class Ticket extends Equatable {
  final int id;
  final String author;
  final String cabinet;
  final TicketCategory category;
  final TicketUrgency urgency;
  final TicketStatus status;
  final String? assignee;
  final String? description;
  final DateTime? createdAt;

  const Ticket({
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

  @override
  List<Object?> get props => [
        id,
        author,
        cabinet,
        category,
        urgency,
        status,
        assignee,
        description,
        createdAt,
      ];
}