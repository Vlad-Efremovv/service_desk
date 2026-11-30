import 'package:sqlite3/sqlite3.dart';
import 'package:backend/db/database.dart';

class TicketValidationException implements Exception {
  final String message;
  TicketValidationException(this.message);
}

class TicketNotFoundException implements Exception {}

class TicketService {
  final Database _db;
  TicketService(this._db);

  List<Map<String, dynamic>> list({String? status}) {
    final List<Row> rows;
    if (status != null && status.isNotEmpty) {
      rows = _db.select(
        'SELECT * FROM tickets WHERE status = ? ORDER BY id DESC',
        [status],
      );
    } else {
      rows = _db.select('SELECT * FROM tickets ORDER BY id DESC');
    }
    return rows.map(rowToMap).toList();
  }

  Map<String, dynamic> getById(int id) {
    final rows = _db.select('SELECT * FROM tickets WHERE id = ?', [id]);
    if (rows.isEmpty) throw TicketNotFoundException();
    return rowToMap(rows.first);
  }

  Map<String, dynamic> create({
    required String author,
    required String cabinet,
    required String category,
    required String urgency,
    required String description,
  }) {
    if ([author, cabinet, category].any((v) => v.trim().isEmpty)) {
      throw TicketValidationException('Заполните обязательные поля: author, cabinet, category');
    }
    
    final now = DateTime.now().toIso8601String();
    _db.execute(
      'INSERT INTO tickets (created_at, author, cabinet, category, urgency, status, description) '
      'VALUES (?, ?, ?, ?, ?, ?, ?)',
      [now, author, cabinet, category, urgency, 'open', description],
    );
    final id = _db.lastInsertRowId;
    return getById(id);
  }

  Map<String, dynamic> updateStatus(int id, String status, {String? assignee}) {
    const allowed = {'open', 'in_progress', 'closed'};
    if (!allowed.contains(status)) {
      throw TicketValidationException('status must be open|in_progress|closed');
    }
    final current = getById(id);
    
    _db.execute(
      'UPDATE tickets SET status=?, assignee=? WHERE id=?',
      [status, assignee ?? current['assignee'], id],
    );

    return getById(id);
  }

  void delete(int id) {
    getById(id);
    _db.execute('DELETE FROM tickets WHERE id = ?', [id]);
  }
}