import 'package:sqlite3/sqlite3.dart';

class InventoryService {
  final Database _db;
  InventoryService(this._db);

  List<Map<String, dynamic>> getAll() {
    final rows = _db.select('SELECT * FROM inventory ORDER BY id ASC');
    return rows.map((row) => Map<String, dynamic>.from(row)).toList();
  }

  Map<String, dynamic> create(Map<String, dynamic> data) {
    _db.execute(
      'INSERT INTO inventory (name, serial_number, location, responsible_person, user_name, usage_start_date) '
      'VALUES (?, ?, ?, ?, ?, ?)',
      [
        data['name'],
        data['serial_number'],
        data['location'],
        data['responsible_person'],
        data['user_name'],
        data['usage_start_date'],
      ],
    );
    final id = _db.lastInsertRowId;
    return getById(id);
  }

  Map<String, dynamic> getById(int id) {
    final rows = _db.select('SELECT * FROM inventory WHERE id = ?', [id]);
    if (rows.isEmpty) throw Exception('Not found');
    return Map<String, dynamic>.from(rows.first);
  }

  Map<String, dynamic> update(int id, Map<String, dynamic> data) {
    _db.execute(
      'UPDATE inventory SET name=?, serial_number=?, location=?, responsible_person=?, user_name=?, usage_start_date=? WHERE id=?',
      [
        data['name'],
        data['serial_number'],
        data['location'],
        data['responsible_person'],
        data['user_name'],
        data['usage_start_date'],
        id,
      ],
    );
    return getById(id);
  }

  void delete(int id) {
    _db.execute('DELETE FROM inventory WHERE id = ?', [id]);
  }
}