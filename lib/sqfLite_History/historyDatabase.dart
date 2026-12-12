// ignore_for_file: file_names

import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'historyModel.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Encrypted DB, named to look meaningless on device storage
const String _dbName = 'w4k9d2m7xq1z8c5v3b6n0a.db';
const String _keyStorageKey = 'hk4t7p2';
// The OLD unencrypted history file (only used once, to move old history over)
const String _oldPlainDbName = 'pesums7836047.db';

class Historydatabase {
  static final Historydatabase _instance =
      Historydatabase._privateConstructor();

  Historydatabase._privateConstructor();

  factory Historydatabase() => _instance;

  static const _secureStorage = FlutterSecureStorage();

  final ValueNotifier<int> historyNotifier = ValueNotifier(0);
  void _notify() => historyNotifier.value++;

  final String tableName = 'history';
  final String columnId = 'id';
  final String columnName = 'name';
  final String columnUrl = 'url';
  final String columnFavico = 'favico';
  final String columnTimestamp = 'timestamp';

  // Same site + same title inside this time = ONE entry (60 * 1000 = 1 minute).
  static const int _sameVisitWindowMs = 60 * 1000;

  // Opens the database only once, even if many calls arrive together.
  Future<Database>? _opening;
  Future<Database> get _db => _opening ??= _open();

  // ---------------------------------------------------------------- key

  static String _generateKey() {
    const chars =
        'A!BCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#\$%^&*';
    final rng = Random.secure();
    return List.generate(48, (_) => chars[rng.nextInt(chars.length)]).join();
  }

  Future<String> _getOrCreateKey() async {
    String? key;
    try {
      key = await _secureStorage.read(key: _keyStorageKey);
    } catch (_) {
      key = null; // unreadable key: a new one is made below
    }
    if (key == null) {
      key = _generateKey();
      await _secureStorage.write(key: _keyStorageKey, value: key);
      debugPrint('New history key generated');
    }
    return key;
  }

  // ------------------------------------------------------------ open

  Future<Database> _openEncrypted(String path, String key) {
    return openDatabase(
      path,
      password: key,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableName (
            $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
            $columnName TEXT NOT NULL,
            $columnUrl TEXT NOT NULL,
            $columnFavico BLOB NOT NULL,
            $columnTimestamp INTEGER NOT NULL
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_history_time ON $tableName ($columnTimestamp)',
        );
      },
    );
  }

  Future<Database> _open() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final path = '${dir.path}/$_dbName';
      final key = await _getOrCreateKey();

      Database db;
      try {
        db = await _openEncrypted(path, key);
      } catch (e) {
        // Key was lost (backup restore / keystore reset): the old encrypted
        // file can never be read again, so start a fresh empty history.
        if (!e.toString().contains('not a database')) rethrow;
        await _deleteDbFiles(path);
        db = await _openEncrypted(path, key);
      }

      await _importOldPlainHistory(db, dir.path);
      return db;
    } catch (e) {
      _opening = null; // allow a retry next time
      rethrow;
    }
  }

  Future<void> _deleteDbFiles(String path) async {
    for (final suffix in ['', '-journal', '-wal', '-shm']) {
      try {
        final f = File('$path$suffix');
        if (await f.exists()) {
          // best effort: overwrite with zeros, then delete
          final len = await f.length();
          if (len > 0) await f.writeAsBytes(Uint8List(len), flush: true);
          await f.delete();
        }
      } catch (_) {}
    }
  }

  // One time: move the old unencrypted history into the encrypted DB.
  Future<void> _importOldPlainHistory(Database db, String dirPath) async {
    final oldPath = '$dirPath/$_oldPlainDbName';
    if (!await File(oldPath).exists()) return;
    try {
      final old = await openDatabase(oldPath); // no password = old plain file
      List<Map<String, Object?>> rows;
      try {
        rows = await old.query(
          tableName,
          columns: [columnName, columnUrl, columnFavico, columnTimestamp],
        );
      } finally {
        await old.close();
      }

      final batch = db.batch();
      for (final r in rows) {
        final name = r[columnName];
        final url = r[columnUrl];
        if (name is! String || url is! String) continue;
        batch.insert(tableName, {
          columnName: name,
          columnUrl: url,
          columnFavico: r[columnFavico] ?? Uint8List(0),
          columnTimestamp: (r[columnTimestamp] as int?) ?? 0,
        });
      }
      await batch.commit(noResult: true);

      // copied safely: remove the unencrypted file
      await _deleteDbFiles(oldPath);

      await _cleanOldDuplicates(db);
    } catch (e) {
      debugPrint('History move failed, will retry next launch: $e');
    }
  }

  // Host without "www." so www.site.com and site.com count as the same site.
  String _hostOf(String url) {
    final host = (Uri.tryParse(url)?.host ?? '').toLowerCase();
    return host.startsWith('www.') ? host.substring(4) : host;
  }

  // Removes quick duplicates (same site + title within 1 minute) from old data.
  Future<void> _cleanOldDuplicates(Database db) async {
    final rows = await db.query(
      tableName,
      columns: [columnId, columnName, columnUrl, columnTimestamp],
      orderBy: '$columnTimestamp DESC',
    );
    final lastSeen = <String, int>{};
    final batch = db.batch();
    var removed = 0;
    for (final r in rows) {
      final key =
          '${_hostOf(r[columnUrl] as String)}|${(r[columnName] as String).toLowerCase()}';
      final ts = (r[columnTimestamp] as int?) ?? 0;
      final newer = lastSeen[key];
      if (newer != null && newer - ts < _sameVisitWindowMs) {
        batch.delete(tableName, where: '$columnId = ?', whereArgs: [r[columnId]]);
        removed++;
      }
      lastSeen[key] = ts;
    }
    if (removed > 0) await batch.commit(noResult: true);
  }

  // ------------------------------------------------------------- API

  Future<void> initializeDatabase() async {
    try {
      await _db;
    } catch (e) {
      debugPrint('Error initializing database: $e');
    }
  }

  Future<List<Map<String, Object?>>> getHistoryList() async {
    final db = await _db;
    return db.query(tableName, orderBy: '$columnTimestamp DESC');
  }

  Future<int> insertHistory(Historymodel history) async {
    final db = await _db;

    final url = history.hstryUrl.trim();
    final name = history.hstryName.trim();

    // --- Reject on empty / whitespace-only ---
    if (url.isEmpty) return 0;
    if (name.isEmpty) return 0;

    // --- Reject literal "null" strings in any case ---
    final urlLower = url.toLowerCase();
    final nameLower = name.toLowerCase();
    if (urlLower == 'null') return 0;
    if (nameLower == 'null') return 0;

    // --- Reject data: URIs ---
    if (urlLower.startsWith('data:')) return 0;
    if (nameLower.contains('data:text/html')) return 0;

    // --- Reject javascript: / blob: schemes ---
    if (urlLower.startsWith('javascript:')) return 0;
    if (urlLower.startsWith('blob:')) return 0;

    // --- Reject about:blank and variants ---
    if (urlLower == 'about:blank' ||
        urlLower.startsWith('about:blank#') ||
        urlLower.startsWith('about:blank?')) {
      return 0;
    }

    // --- Reject anything that isn't a real http(s) URL ---
    final parsed = Uri.tryParse(url);
    if (parsed == null) return 0;
    if (!(parsed.isScheme('HTTP') || parsed.isScheme('HTTPS'))) return 0;
    if (parsed.host.isEmpty) return 0;

    final host = _hostOf(url);

    final result = await db.transaction<int>((txn) async {
      final now = DateTime.now().millisecondsSinceEpoch;

      // 1. Look ONLY at visits from the last minute.
      final recent = await txn.query(
        tableName,
        columns: [columnId, columnName, columnUrl],
        where: '$columnTimestamp >= ?',
        whereArgs: [now - _sameVisitWindowMs],
        orderBy: '$columnTimestamp DESC',
      );

      // 2. Is it the same visit? (same URL, or same site + same title)
      int? sameVisitId;
      for (final r in recent) {
        final rUrl = r[columnUrl] as String;
        final rName = r[columnName] as String;
        final sameUrl = rUrl == url;
        final sameSiteAndTitle =
            rName.toLowerCase() == nameLower && _hostOf(rUrl) == host;
        if (sameUrl || sameSiteAndTitle) {
          sameVisitId = r[columnId] as int;
          break;
        }
      }

      // 3a. Same visit: update that row (latest URL, title, time, icon).
      if (sameVisitId != null) {
        return txn.update(
          tableName,
          {
            columnName: name,
            columnUrl: url,
            columnTimestamp: now,
            if (history.favico != null) columnFavico: history.favico,
          },
          where: '$columnId = ?',
          whereArgs: [sameVisitId],
        );
      }

      // 3b. New visit (never seen, or last seen more than 1 minute ago): add it.
      return txn.insert(
        tableName,
        history.toMap()
          ..remove(columnId)
          ..[columnUrl] = url
          ..[columnName] = name
          ..[columnTimestamp] = now,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    });

    if (result > 0) _notify();
    return result;
  }

  Future<bool> isHistoryEntryExists(String url) async {
    final db = await _db;
    final result = await db.query(
      tableName,
      columns: [columnId],
      where: '$columnUrl = ?',
      whereArgs: [url],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  Future<int> deleteAll() async {
    final db = await _db;
    final result = await db.delete(tableName);
    if (result > 0) _notify();
    return result;
  }

  Future<int> deleteONE(int id) async {
    final db = await _db;
    final result = await db.delete(
      tableName,
      where: '$columnId = ?',
      whereArgs: [id],
    );
    if (result > 0) _notify();
    return result;
  }
}