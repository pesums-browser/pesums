import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pesums/password_manager/pm_db_md.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';

// DB named to look meaningless on device storage
const String _dbName = 'f8a7we5iuyqwe08tyq3475q57q489ytoqweity49.db';
const String _keyStorageKey = 'cxv91mz';
const String _tableName = 'entries';

class CredentialDb {
  static final CredentialDb _instance = CredentialDb._internal();
  factory CredentialDb() => _instance;
  CredentialDb._internal();

  static Database? _database;
  static const _secureStorage = FlutterSecureStorage();

  // Generates a random 48-char key mixing uppercase, lowercase, digits, symbols
  static String _generateKey() {
    const chars =
        'A!BCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#\$%^&*';
    final rng = Random.secure();
    return List.generate(48, (_) => chars[rng.nextInt(chars.length)]).join();
  }

  Future<String> _getOrCreateKey() async {
    String? key = await _secureStorage.read(key: _keyStorageKey);
    if (key == null) {
      key = _generateKey();
      await _secureStorage.write(key: _keyStorageKey, value: key);
      debugPrint('New vault key generated');
    }
    return key;
  }

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) return _database!;
    await init();
    return _database!;
  }

  Future<void> init() async {
    final Directory dir = await getApplicationDocumentsDirectory();
    final String path = '${dir.path}/$_dbName';
    final String key = await _getOrCreateKey();

    _database = await openDatabase(
      path,
      password: key,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id       INTEGER PRIMARY KEY AUTOINCREMENT,
            email    TEXT,
            password TEXT,
            domain   TEXT
          )
        ''');
      },
    );
  }

  Future<List<CredentialEntry>> getAll() async {
    final db = await database;
    final List<Map<String, Object?>> rows =
        await db.query(_tableName, orderBy: 'domain ASC');
    return rows.map((r) => CredentialEntry.fromMap(r)).toList();
  }

  Future<int> insert(CredentialEntry entry) async {
    final db = await database;
    // Update if same domain+email already exists, else insert
    final existing = await db.query(
      _tableName,
      where: 'domain = ? AND email = ?',
      whereArgs: [entry.domain, entry.email],
    );
    if (existing.isNotEmpty) {
      return await db.update(
        _tableName,
        entry.toMap(),
        where: 'domain = ? AND email = ?',
        whereArgs: [entry.domain, entry.email],
      );
    }
    return await db.insert(_tableName, entry.toMap());
  }

  Future<int> update(CredentialEntry entry) async {
    final db = await database;
    return await db.update(
      _tableName,
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await database;
    return await db.delete(_tableName, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteAll() async {
    final db = await database;
    return await db.delete(_tableName);
  }

  Future<int> count() async {
    final db = await database;
    final result =
        await db.rawQuery('SELECT COUNT(*) FROM $_tableName');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}