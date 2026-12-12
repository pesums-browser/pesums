import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pesums/book_marks/code/model_book_marks.dart';

class BookmarkDB {
  static final BookmarkDB _instance = BookmarkDB._privateConstructor();
  BookmarkDB._privateConstructor();
  factory BookmarkDB() => _instance;

  static Database? _database;

  final String tableName = 'bkmk';
  final String columnId = 'id';
  final String columnName = 'name';
  final String columnUrl = 'url';
  final String columnFavico = 'favico';

  /// Ensures the database is open, opening it if needed. Safe to call
  /// repeatedly — sqflite/this class both guard against double-opening.
  Future<Database> _ensureOpen() async {
    if (_database != null && _database!.isOpen) return _database!;

    final directory = await getApplicationDocumentsDirectory();
    // p.join correctly inserts the platform path separator — the previous
    // string-concatenation version produced a malformed path (e.g.
    // ".../app_flutterpesumsbookmarks.db" instead of a file inside the
    // directory), which is not just a bug, it silently pointed at the wrong
    // location any time the directory path didn't happen to already end in
    // a separator.
    final path = p.join(directory.path, 'pesumsbookmarks.db');

    _database = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableName (
            $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
            $columnName TEXT NOT NULL,
            $columnUrl TEXT NOT NULL UNIQUE,
            $columnFavico BLOB
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // Placeholder for future schema migrations. Keeping this here
        // means upgrading the `version` number later won't silently no-op
        // on devices that already have an older schema installed.
        if (oldVersion < 2) {
          // Example of how a future migration would look:
          // await db.execute('ALTER TABLE $tableName ADD COLUMN ...');
        }
      },
    );
    return _database!;
  }

  /// Kept for existing call sites that call this explicitly before using
  /// the DB. Safe to call multiple times.
  Future<void> initializeDatabase() async => _ensureOpen();

  // ---- CRUD ----

  Future<List<Map<String, Object?>>> getEmpList() async {
    final db = await _ensureOpen();
    return db.query(tableName, orderBy: columnName);
  }

  /// Inserts a bookmark. Returns the new row id, or null if a bookmark
  /// for this URL already exists (uniqueness is enforced on `url`, not
  /// `name` — two different pages very often share a generic title like
  /// "Home" or "Login", and that should never block bookmarking).
  Future<int?> insertEmp(Bookmark bookmark) async {
    final db = await _ensureOpen();
    try {
      return await db.insert(
        tableName,
        bookmark.toMap(),
        conflictAlgorithm: ConflictAlgorithm.fail,
      );
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        return null; // already bookmarked
      }
      rethrow;
    }
  }

  Future<int> updateEmp(Bookmark bookmark) async {
    final db = await _ensureOpen();
    return db.update(
      tableName,
      bookmark.toMap(),
      where: '$columnId = ?',
      whereArgs: [bookmark.id],
    );
  }

  Future<int> deleteEmp(Bookmark bookmark) async {
    final db = await _ensureOpen();
    return db.delete(
      tableName,
      where: '$columnId = ?',
      whereArgs: [bookmark.id],
    );
  }

  Future<int> countEmp() async {
    final db = await _ensureOpen();
    final result =
        await db.rawQuery('SELECT COUNT(*) AS count FROM $tableName');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> deleteAll() async {
    final db = await _ensureOpen();
    return db.delete(tableName);
  }

  Future<bool> isBookmarkExists(String url) async {
    final db = await _ensureOpen();
    final result = await db.query(
      tableName,
      where: '$columnUrl = ?',
      whereArgs: [url],
    );
    return result.isNotEmpty;
  }
}