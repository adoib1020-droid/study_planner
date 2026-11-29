import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

Database? _db;

// Open or create the database and table
Future<void> initDatabase() async {
  final dbPath = await getDatabasesPath();
  final path = join(dbPath, 'goals.db');

  _db = await openDatabase(
    path,
    version: 1,
    onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE goals(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          subject TEXT,
          hours INTEGER,
          done INTEGER
        )
      ''');
    },
  );
}

// Insert a new goal and return its id
Future<int> insertGoal(Map<String, dynamic> goal) async {
  return await _db!.insert('goals', {
    'subject': goal['subject'],
    'hours': goal['hours'],
    'done': goal['done'] ? 1 : 0,
  });
}

// Get all saved goals
Future<List<Map<String, dynamic>>> getGoals() async {
  final rows = await _db!.query('goals');
  return rows.map((row) {
    return {
      'id': row['id'],
      'subject': row['subject'],
      'hours': row['hours'],
      'done': row['done'] == 1,
    };
  }).toList();
}

// Update done status of a goal
Future<void> updateGoal(int id, bool done) async {
  await _db!.update(
    'goals',
    {'done': done ? 1 : 0},
    where: 'id = ?',
    whereArgs: [id],
  );
}

// Delete a goal by id
Future<void> deleteGoal(int id) async {
  await _db!.delete(
    'goals',
    where: 'id = ?',
    whereArgs: [id],
  );
}