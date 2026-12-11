import 'package:sqlite3/sqlite3.dart';

Database openDatabase() {
  final db = sqlite3.open('tickets.db');
  
  db.execute('''
    CREATE TABLE IF NOT EXISTS tickets (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      created_at TEXT NOT NULL,
      author TEXT NOT NULL,
      cabinet TEXT NOT NULL,
      category TEXT NOT NULL,
      urgency TEXT DEFAULT 'normal',
      status TEXT DEFAULT 'open',
      assignee TEXT,
      description TEXT
    );
  ''');

  db.execute('''
    CREATE TABLE IF NOT EXISTS inventory (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      serial_number TEXT NOT NULL,
      location TEXT NOT NULL,
      responsible_person TEXT NOT NULL,
      user_name TEXT NOT NULL,
      usage_start_date TEXT NOT NULL
    );
  ''');

  
  return db;
}

Map<String, dynamic> rowToMap(Row row) => {
      'id': row['id'],
      'created_at': row['created_at'],
      'author': row['author'],
      'cabinet': row['cabinet'],
      'category': row['category'],
      'urgency': row['urgency'],
      'status': row['status'],
      'assignee': row['assignee'],
      'description': row['description'],
    };