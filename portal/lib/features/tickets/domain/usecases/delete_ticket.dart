import '../repositories/ticket_repository.dart';

class DeleteTicket {
  final TicketRepository _repository;

  const DeleteTicket(this._repository);

  Future<void> call(int id) {
    return _repository.delete(id);
  }
}