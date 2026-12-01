import '../entities/ticket.dart';

abstract interface class TicketRepository {
  Future<List<Ticket>> fetchAll({TicketStatus? status});
  Future<Ticket> fetchOne(int id);
  
  Future<void> create({
    required String author,
    required String cabinet,
    required TicketCategory category,
    required TicketUrgency urgency,
    String? description,
  });
  
  Future<void> updateStatus(int id, TicketStatus status, {String? assignee});
  
  Future<void> delete(int id);
}