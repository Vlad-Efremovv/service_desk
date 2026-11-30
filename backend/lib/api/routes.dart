import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:backend/logic/ticket_service.dart';
import 'package:backend/utils/json.dart';

Router buildRouter(Database db) {
  final service = TicketService(db);
  final router = Router();

  // --- CORS (Preflight) ---
  router.options('/<ignored|.*>', (Request req) {
    return Response.ok('', headers: {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, PATCH, DELETE, OPTIONS',
      'Access-Control-Allow-Headers': 'Origin, Content-Type, Accept, Authorization',
    });
  });

  // CREATE
  router.post('/api/tickets', (Request req) async {
    try {
      final data = await readJsonBody(req);

      print(data);

      final ticket = service.create(
        author: data['author']?.toString() ?? '',
        cabinet: data['cabinet']?.toString() ?? '',
        category: data['category']?.toString() ?? '',
        urgency: data['urgency']?.toString() ?? 'normal',
        description: data['description']?.toString() ?? '',
      );
      return jsonResponse(ticket, status: 201);
    } on TicketValidationException catch (e) {
      return jsonResponse({'error': e.message}, status: 400);
    } catch (e) {
      return jsonResponse({'error': e.toString()}, status: 500);
    }
  });

  // READ: список
  router.get('/api/tickets', (Request req) {
    try {    
      final status = req.url.queryParameters['status'];
      return jsonResponse(service.list(status: status));
    } catch (e) {
      return jsonResponse({'error': e.toString()}, status: 500);
    }
  });

  // READ: один
  router.get('/api/tickets/<id>', (Request req, String id) {
    try {
      final ticketId = int.tryParse(id);
      if (ticketId == null) return jsonResponse({'error': 'Bad id'}, status: 400);
      return jsonResponse(service.getById(ticketId));
    } on TicketNotFoundException {
      return jsonResponse({'error': 'Not found'}, status: 404);
    } catch (e) {
      return jsonResponse({'error': e.toString()}, status: 500);
    }
  });

  // UPDATE: только статус (и опционально исполнитель)
  router.patch('/api/tickets/<id>/status', (Request req, String id) async {
    try {
      final ticketId = int.tryParse(id);
      if (ticketId == null) return jsonResponse({'error': 'Bad id'}, status: 400);
      final data = await readJsonBody(req);

      print(id);
      print(data);

      final status = data['status']?.toString() ?? '';
      final assignee = data['assignee']?.toString();
      final ticket = service.updateStatus(ticketId, status, assignee: assignee);
      return jsonResponse(ticket);
    } on TicketNotFoundException {
      return jsonResponse({'error': 'Not found'}, status: 404);
    } on TicketValidationException catch (e) {
      return jsonResponse({'error': e.message}, status: 400);
    } catch (e) {
      return jsonResponse({'error': e.toString()}, status: 500);
    }
  });

  // DELETE
  router.delete('/api/tickets/<id>', (Request req, String id) {
    try {
      final ticketId = int.tryParse(id);
      if (ticketId == null) return jsonResponse({'error': 'Bad id'}, status: 400);
      service.delete(ticketId);
      return jsonResponse({'deleted': ticketId});
    } on TicketNotFoundException {
      return jsonResponse({'error': 'Not found'}, status: 404);
    } catch (e) {
      return jsonResponse({'error': e.toString()}, status: 500);
    }
  });

  return router;
}