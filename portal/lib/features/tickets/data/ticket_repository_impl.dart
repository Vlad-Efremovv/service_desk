import '../domain/entities/ticket.dart';
import '../domain/repositories/ticket_repository.dart';
import 'models/ticket_dto_mapper.dart';
import 'ticket_api.dart';

class TicketRepositoryImpl implements TicketRepository {
  final TicketApi _api;

  TicketRepositoryImpl(this._api);

  @override
  Future<List<Ticket>> fetchAll({TicketStatus? status}) async {
    final models = await _api.fetchAll(status: status?.api);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<Ticket> fetchOne(int id) async {
    final model = await _api.fetchOne(id);
    return model.toEntity();
  }

  @override
  Future<void> create({
    required String author,
    required String cabinet,
    required TicketCategory category,
    required TicketUrgency urgency,
    String? description,
  }) async {
    await _api.create({
      'author': author,
      'cabinet': cabinet,
      'category': category.api,
      'urgency': urgency.api,
      if (description != null && description.trim().isNotEmpty) 
        'description': description.trim(),
    });
  }

  @override
  Future<void> updateStatus(
    int id, 
    TicketStatus status, {
    String? assignee,
  }) async {
    await _api.updateStatus(id, {
      'status': status.api,
      if (assignee != null && assignee.trim().isNotEmpty) 
        'assignee': assignee.trim(),
    });
  }

  @override
  Future<void> delete(int id) async {
    await _api.delete(id);
  }
}