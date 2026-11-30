import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ticket.dart';

class TicketApi {
  // Для Flutter Web на другой машине: замени на IP виртуалки.
  // ВАЖНО: CORS! Если бэкенд не отдаёт Access-Control-Allow-Origin,
  // браузер заблокирует запросы. См. раздел 6.
  static const baseUrl = 'http://localhost:8080';

  Future<List<Ticket>> fetchAll({TicketStatus? status}) async {
    final uri = Uri.parse('$baseUrl/api/tickets').replace(
      queryParameters: status != null ? {'status': status.api} : null,
    );
    final r = await http.get(uri);
    if (r.statusCode != 200) {
      throw Exception('GET /tickets → ${r.statusCode}');
    }
    final data = jsonDecode(utf8.decode(r.bodyBytes)) as List;
    return data.map((e) => Ticket.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Ticket> fetchOne(int id) async {
    final r = await http.get(Uri.parse('$baseUrl/api/tickets/$id'));
    if (r.statusCode != 200) throw Exception('GET /tickets/$id → ${r.statusCode}');
    return Ticket.fromJson(jsonDecode(utf8.decode(r.bodyBytes)));
  }

  Future<void> updateStatus(int id, TicketStatus status, {String? assignee}) async {
    final r = await http.patch(
      Uri.parse('$baseUrl/api/tickets/$id/status'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'status': status.api,
        if (assignee != null && assignee.isNotEmpty) 'assignee': assignee,
      }),
    );
    if (r.statusCode >= 300) throw Exception('PATCH → ${r.statusCode}: ${r.body}');
  }

  Future<void> delete(int id) async {
    final r = await http.delete(Uri.parse('$baseUrl/api/tickets/$id'));
    if (r.statusCode >= 300) throw Exception('DELETE → ${r.statusCode}');
  }

    Future<void> create({
    required String author,
    required String cabinet,
    required String category,
    required String urgency,
    String? description,
  }) async {
    final r = await http.post(
      Uri.parse('$baseUrl/api/tickets'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'author': author,
        'cabinet': cabinet,
        'category': category,
        'urgency': urgency,
        if (description != null && description.isNotEmpty) 'description': description,
      }),
    );
    if (r.statusCode >= 300) {
      throw Exception('Ошибка создания: ${r.statusCode} ${r.body}');
    }
  }
}