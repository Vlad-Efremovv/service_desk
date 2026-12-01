import '../entities/ticket.dart';
import '../repositories/ticket_repository.dart';

class FetchTicket {
  final TicketRepository _repository;

  const FetchTicket(this._repository);

  Future<Ticket> call(int id) {
    return _repository.fetchOne(id);
  }
}