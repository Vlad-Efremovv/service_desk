import '../../domain/entities/ticket.dart';
import 'ticket_model.dart';

extension TicketModelMapper on TicketModel {
  /// Из ответа сервера (DTO) в бизнес-сущность (Entity)
  Ticket toEntity() {
    return Ticket(
      id: id,
      author: author,
      cabinet: cabinet,
      category: TicketCategory.fromApi(category),
      urgency: TicketUrgency.fromApi(urgency),
      status: TicketStatus.fromApi(status),
      assignee: assignee,
      description: description,
      createdAt: createdAt != null ? DateTime.tryParse(createdAt!) : null,
    );
  }
}