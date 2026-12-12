import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class VisitDB {
  static Database? _db;

  static Future<Database> get db async {
    _db ??= await _init();
    return _db!;
  }
static Future<void> init() async {
  _db = await _init();
}
  static Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'visits.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE visits (
            host TEXT PRIMARY KEY,
            last_visit INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  static Future<void> saveVisit(String host) async {
    final database = await db;
    await database.insert(
      'visits',
      {
        'host': host,
        'last_visit': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<DateTime?> getLastVisit(String host) async {
    final database = await db;
    final result = await database.query(
      'visits',
      where: 'host = ?',
      whereArgs: [host],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return DateTime.fromMillisecondsSinceEpoch(result.first['last_visit'] as int);
  }
}