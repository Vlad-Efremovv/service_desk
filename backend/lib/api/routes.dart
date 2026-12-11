import 'package:backend/logic/inventory_service.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:backend/logic/ticket_service.dart';
import 'package:backend/utils/json.dart';

Router buildRouter(Database db) {
  final ticketService = TicketService(db);
  final inventoryService = InventoryService(db);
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

      final ticket = ticketService.create(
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
      return jsonResponse(ticketService.list(status: status));
    } catch (e) {
      return jsonResponse({'error': e.toString()}, status: 500);
    }
  });

  // READ: один
  router.get('/api/tickets/<id>', (Request req, String id) {
    try {
      final ticketId = int.tryParse(id);
      if (ticketId == null) return jsonResponse({'error': 'Bad id'}, status: 400);
      return jsonResponse(ticketService.getById(ticketId));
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
      final ticket = ticketService.updateStatus(ticketId, status, assignee: assignee);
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
      ticketService.delete(ticketId);
      return jsonResponse({'deleted': ticketId});
    } on TicketNotFoundException {
      return jsonResponse({'error': 'Not found'}, status: 404);
    } catch (e) {
      return jsonResponse({'error': e.toString()}, status: 500);
    }
  });

  router.get('/api/inventory', (Request req) {
    try {
      return jsonResponse(inventoryService.getAll());
    } catch (e) {
      return jsonResponse({'error': e.toString()}, status: 500);
    }
  });

    router.post('/api/inventory', (Request req) async {
    try {
      final data = await readJsonBody(req);
     
      final item = inventoryService.create(data);
      return jsonResponse(item, status: 201);
    } catch (e) {
      return jsonResponse({'error': e.toString()}, status: 500);
    }
  });
  
  router.put('/api/inventory/<id>', (Request req, String id) async {
    try {
      final data = await readJsonBody(req);
      final item = inventoryService.update(int.parse(id), data);
      return jsonResponse(item);
    } catch (e) {
      return jsonResponse({'error': e.toString()}, status: 500);
    }
  });

  router.delete('/api/inventory/<id>', (Request req, String id) {
    try {
      inventoryService.delete(int.parse(id));
      return jsonResponse({'deleted': id});
    } catch (e) {
      return jsonResponse({'error': e.toString()}, status: 500);
    }
  });

  return router;
}