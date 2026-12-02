import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/organizer_item.dart';

class LocalDatabase {
  LocalDatabase._();
  static final LocalDatabase instance = LocalDatabase._();
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final path = p.join(await getDatabasesPath(), 'life_organizer.db');
    _db = await openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE items(
          id TEXT PRIMARY KEY, text TEXT NOT NULL, category TEXT NOT NULL,
          created_at TEXT NOT NULL, due_at TEXT, is_done INTEGER NOT NULL DEFAULT 0
        )
      ''');
    });
    return _db!;
  }

  Future<List<OrganizerItem>> all() async {
    final db = await database;
    final rows = await db.query('items', orderBy: 'created_at DESC');
    return rows.map(OrganizerItem.fromMap).toList();
  }

  Future<void> insert(OrganizerItem item) async {
    final db = await database;
    await db.insert('items', item.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> toggle(OrganizerItem item) async {
    final db = await database;
    await db.update('items', {'is_done': item.isDone ? 0 : 1},
        where: 'id = ?', whereArgs: [item.id]);
  }

  Future<void> delete(String id) async {
    final db = await database;
    await db.delete('items', where: 'id = ?', whereArgs: [id]);
  }
}
