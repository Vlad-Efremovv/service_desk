import '../entities/ticket.dart';
import '../repositories/ticket_repository.dart';

class FetchTickets {
  final TicketRepository _repository;

  const FetchTickets(this._repository);

  Future<List<Ticket>> call({TicketStatus? status}) {
    return _repository.fetchAll(status: status);
  }
}