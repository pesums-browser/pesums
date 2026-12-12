// ignore_for_file: file_names, avoid_print

import 'dart:io';
import 'dart:math';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:synchronized/synchronized.dart';
import 'modelofrecentsearch.dart';

class RecentSearchingShortcutsdatabase {
  static final RecentSearchingShortcutsdatabase _myDatabase =
      RecentSearchingShortcutsdatabase._privateConstructor();
  static final Lock lock = Lock();

  // Private constructor
  RecentSearchingShortcutsdatabase._privateConstructor();

  // Database instance
  static Database? _database;

  // Singleton factory
  factory RecentSearchingShortcutsdatabase() {
    return _myDatabase;
  }

  // Table details
  final String tableName = 'rssc';
  final String columnId = 'id';
  final String columnSearchText = 'searchtext';
  final String columnWebUrl = 'weburl';
  final String columnWebIco = 'webico';

  // Initialize database with synchronization
   // ===== PRIVACY: encrypted recent-searches database (replaces old initializeDatabase) =====
  static const String _encDbName = 'm3d8v1x6k2q9z4b7c5n0.db';
  static const String _encKeyName = 'rk5y1q8';
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static Future<void>? _initFuture;

  static String _generateKey() {
    const chars =
        'A!BCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#\$%^&*';
    final rng = Random.secure();
    return List.generate(48, (_) => chars[rng.nextInt(chars.length)]).join();
  }

  Future<String> _getOrCreateKey() async {
    String? key;
    try {
      key = await _secureStorage.read(key: _encKeyName);
    } catch (_) {
      key = null; // unreadable key: a new one is made below
    }
    if (key == null) {
      key = _generateKey();
      await _secureStorage.write(key: _encKeyName, value: key);
    }
    return key;
  }

  Future<Database> _openDb(String path, {String? key}) {
    return openDatabase(
      path,
      password: key,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('CREATE TABLE $tableName ('
            '$columnId INTEGER PRIMARY KEY AUTOINCREMENT, '
            '$columnSearchText TEXT NOT NULL UNIQUE, $columnWebIco BLOB, $columnWebUrl TEXT NOT NULL UNIQUE)');
      },
    );
  }

  Future<void> _deleteDbFiles(String path) async {
    for (final suffix in ['', '-journal', '-wal', '-shm']) {
      try {
        final f = File('$path$suffix');
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }
  }

  // Many callers can ask for the database at once: only ONE opens it.
  Future<void> initializeDatabase() {
    if (_database != null && _database!.isOpen) return Future.value();
    return _initFuture ??= _initEncrypted().whenComplete(() {
      _initFuture = null;
    });
  }

  Future<void> _initEncrypted() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final path = '${dir.path}/$_encDbName';
      final key = await _getOrCreateKey();

      Database db;
      try {
        db = await _openDb(path, key: key);
      } catch (e) {
        // Key was lost (backup restore / keystore reset): that file can never
        // be read again, so start fresh instead of crashing.
        if (!e.toString().contains('not a database')) rethrow;
        await _deleteDbFiles(path);
        db = await _openDb(path, key: key);
      }

      await _importOldPlainSearches(db, dir.path);
      _database = db; // only now can the rest of the app use it
    } catch (e) {
      print("Database initialization error: $e");
      // Never fall back to an unencrypted file: memory-only for this run.
      _database = await _openDb(inMemoryDatabasePath);
    }
  }

  // One time: copy the old unencrypted searches (same ids, same order) into
  // the encrypted DB, then delete the old file.
  Future<void> _importOldPlainSearches(Database db, String dirPath) async {
    final oldPath = '$dirPath/recentvisitedandsearched.db';
    if (!await File(oldPath).exists()) return;
    try {
      final old = await openDatabase(oldPath); // no password = old plain file
      List<Map<String, Object?>> rows;
      try {
        rows = await old.query(tableName);
      } finally {
        await old.close();
      }
      final batch = db.batch();
      for (final r in rows) {
        batch.insert(
          tableName,
          {
            columnId: r[columnId],
            columnSearchText: r[columnSearchText],
            columnWebUrl: r[columnWebUrl],
            columnWebIco: r[columnWebIco],
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      await batch.commit(noResult: true);
      await _deleteDbFiles(oldPath);
    } catch (e) {
      print('Recent searches move failed, will retry next launch: $e');
    }
  }
  // ===== end of privacy block =====

  // Ensure database is initialized
  Future<Database> get _getDatabase async {
    if (_database == null) {
      await initializeDatabase();
    }
    return _database!;
  }

Future<List<Map<String, Object?>>> getAllSearches() async {
  final db = await _getDatabase;
  return await db.query(tableName, orderBy: '$columnId DESC');
}






// Add this method — upsert by weburl, update id to make it "recent" (highest id = most recent)
Future<void> upsertSearch(RecentsrxModel search) async {
  return await safeExecute(() async {
    // Check if URL already exists
    final existing = await _database!.query(
      tableName,
      where: '$columnWebUrl = ?',
      whereArgs: [search.rsscWebUrl],
    );

    if (existing.isNotEmpty) {
      // Delete old entry — re-insert to get new auto-increment id (moves to top)
      final oldId = existing.first[columnId] as int;
      await _database!.delete(tableName,
          where: '$columnId = ?', whereArgs: [oldId]);
    }

    // Insert fresh — gets highest id = appears at top
    await _database!.insert(
      tableName,
      {
        columnSearchText: search.rsscSearchText,
        columnWebUrl: search.rsscWebUrl,
        columnWebIco: search.rsscWebIco,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  });
}










  // Insert new record
  Future<int> insertSearch(RecentsrxModel search) async {
    final db = await _getDatabase;
    return await db.insert(tableName, search.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Update a record
  Future<int> updateSearch(RecentsrxModel search) async {
    final db = await _getDatabase;
    return await db.update(tableName, search.toMap(),
        where: '$columnId = ?', whereArgs: [search.id]);
  }

  // Delete a record
  Future<int> deleteSearch(int id) async {
    final db = await _getDatabase;
    return await db.delete(tableName, where: '$columnId = ?', whereArgs: [id]);
  }

  // Count total searches
  Future<int> countSearches() async {
    final db = await _getDatabase;
    List<Map<String, Object?>> result =
        await db.rawQuery('SELECT COUNT(*) FROM $tableName');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // Check if a search already exists
  Future<bool> isSearchExists(String searchText) async {
    final db = await _getDatabase;
    List<Map<String, Object?>> result = await db.query(
      tableName,
      where: '$columnSearchText = ?',
      whereArgs: [searchText],
    );
    return result.isNotEmpty;
  }

  Future<T> safeExecute<T>(Future<T> Function() task,
      {int retries = 27,
      Duration delay = const Duration(microseconds: 64)}) async {
    for (int i = 0; i < retries; i++) {
      try {
        return await lock.synchronized(() async {
          if (_database == null) {
            await initializeDatabase();
          }
          return await task();
        });
      } catch (e) {
        if (e.toString().contains('locked')) {
          await Future.delayed(delay);
        } else {
          rethrow;
        }
      }
    }

    throw Exception('Database remained locked after $retries retries');
  }

  // Delete all records
  Future<int> deleteAllSearches() async {
    return await safeExecute(() async {
      await _database!.execute('DELETE FROM $tableName');
      await _database!.execute(
          'UPDATE SQLITE_SEQUENCE SET seq = 0 WHERE name="$tableName"');
      return 0;
    });
  }
}