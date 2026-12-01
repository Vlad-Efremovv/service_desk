import '../entities/ticket.dart';
import '../repositories/ticket_repository.dart';

class CreateTicket {
  final TicketRepository _repository;

  const CreateTicket(this._repository);

  Future<void> call({
    required String author,
    required String cabinet,
    required TicketCategory category,
    required TicketUrgency urgency,
    String? description,
  }) {
    return _repository.create(
      author: author,
      cabinet: cabinet,
      category: category,
      urgency: urgency,
      description: description,
    );
  }
}