import '../entities/ticket.dart';
import '../repositories/ticket_repository.dart';

class UpdateTicketStatus {
  final TicketRepository _repository;

  const UpdateTicketStatus(this._repository);

  Future<void> call(int id, TicketStatus status, {String? assignee}) {
    return _repository.updateStatus(id, status, assignee: assignee);
  }
}