import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:synchronized/synchronized.dart';

class SettingsDatabase {
  static final SettingsDatabase _instance = SettingsDatabase._internal();
  factory SettingsDatabase() => _instance;
  SettingsDatabase._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await openDatabase(
      'xyz.db',
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE settings (
            id INTEGER PRIMARY KEY,
            selectedSearchEngine INTEGER
          );
        ''');
        await db.insert('settings', {'id': 1, 'selectedSearchEngine': 2});
      },
    );
    return _database!;
  }

  Future<void> updateSelectedSearchEngine(int value) async {
    final db = await database;
    await db.update(
      'settings',
      {'selectedSearchEngine': value},
      where: 'id = 1',
    );
  }

  Future<int?> getSelectedSearchEngine() async {
    final db = await database;
    final result = await db.query(
      'settings',
      where: 'id = 1',
    );
    return result.isEmpty ? null : result.first['selectedSearchEngine'] as int?;
  }
}

class CustomSearchEngineasDefault {
  static final CustomSearchEngineasDefault _instance =
      CustomSearchEngineasDefault._internal();
  factory CustomSearchEngineasDefault() => _instance;
  CustomSearchEngineasDefault._internal();

  static Database? _database;

  static final Lock lock = Lock();

  final String tableName = 'xcse';
  final String columnId = 'id';
  final String columnUrl = 'url';

  Future<void> initializeDatabase() async {
    try {
      Directory directory = await getApplicationDocumentsDirectory();
      String path = '${directory.path}/cse.db';

      _database = await openDatabase(
        path,
        version: 2, // bump if adding more columns
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE $tableName (
              $columnId INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
              $columnUrl TEXT NOT NULL

            )
          ''');
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await db.execute('''
              CREATE TABLE temp_$tableName (
                $columnId INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
                $columnUrl TEXT NOT NULL
              )
            ''');

            await db.execute('''
              INSERT INTO temp_$tableName (
                $columnId, $columnUrl
              )
              SELECT $columnId,  $columnUrl
              FROM $tableName
            ''');

            await db.execute('DROP TABLE $tableName');
            await db
                .execute('ALTER TABLE temp_$tableName RENAME TO $tableName');
          }
        },
      );
    } catch (e) {
     debugPrint('Error initializing database: $e');
      Directory directory = await getApplicationDocumentsDirectory();
      String path = '${directory.path}/cse.db';
      _database = await openDatabase(path, version: 2);
    }
  }

  Future<T> safeExecute<T>(Future<T> Function() task,
      {int retries = 27,
      Duration delay = const Duration(microseconds: 64)}) async {
    await initializeDatabase();

    for (int i = 0; i < retries; i++) {
      try {
        return await lock.synchronized(() => task());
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

  Future<List<Map<String, Object?>>> getEmpList() async {
    return await safeExecute(
        () => _database!.query(tableName, orderBy: columnUrl));
  }

  Future<int> getMaxId() async {
    return await safeExecute(() async {
      var result =
          await _database!.rawQuery('SELECT MAX($columnId) FROM $tableName');
      int maxId = result[0]['MAX($columnId)'] as int? ?? 0;
      return maxId;
    });
  }
  Future<int> insertEmp(Csem csem) async {
    await initializeDatabase();

    return await _database!.insert(
      tableName,
      csem.toMap(),
      conflictAlgorithm:
          ConflictAlgorithm.ignore,
    );
  }
 

  Future<int> updateEmp(Csem csem) async {
    return await safeExecute(() async {
      if (csem.url != "about:blank" &&
          csem.url != "data:text/html;charset=utf-8;base64,") {
        return await _database!.update(tableName, csem.toMap(),
            where: '$columnId= ?', whereArgs: [csem.id]);
      }
      return 0;
    });
  }

  Future<int> deleteCSE(Csem csem) async {
    return await safeExecute(() async {
      int rowsDeleted = await _database!
          .delete(tableName, where: '$columnId = ?', whereArgs: [csem.id]);

      await _database!.transaction((txn) async {
        await txn.execute(
          'UPDATE $tableName SET $columnId = $columnId - 1 WHERE $columnId > ?',
          [csem.id],
        );
      });

      return rowsDeleted;
    });
  }

  Future<int> countEmp() async {
    return await safeExecute(() async {
      List<Map<String, Object?>> result =
          await _database!.rawQuery('SELECT COUNT(*) FROM $tableName');
      return Sqflite.firstIntValue(result) ?? 0;
    });
  }

  Future<int> uCSE(Csem csem) async {
    return await safeExecute(() async {
      return await _database!.update(
        tableName,
        {
          'url': csem.url,
        },
        where: "id = ?",
        whereArgs: [csem.id],
      );
    });
  }

  Future<bool> isCsemExists(String name) async {
    return await safeExecute(() async {
      if (!_database!.isOpen) {
        await initializeDatabase();
      }
      List<Map<String, Object?>> result = await _database!.query(
        tableName,
        where: '$columnUrl = ?',
        whereArgs: [name],
      );
      return result.isNotEmpty;
    });
  }

  Future<int> deleteAll() async {
    return await safeExecute(() async {
      await _database!.execute('DELETE FROM $tableName');
      await _database!.execute(
          'UPDATE SQLITE_SEQUENCE SET seq = 0 WHERE name="$tableName"');
      return 0;
    });
  }
}

Csem toCsem(Map<String, Object?> map) => Csem.toEmp(map);

class Csem {
  final int? id;

  final String url;

  Csem({
    this.id,
    required this.url,
  });

  // convert to Map
  Map<String, dynamic> toMap() => {
        if (id != null) "id": id,
        "url": url,
      };

  // convert Map to Csem
  factory Csem.toEmp(Map<String, dynamic> map) => Csem(
        id: map["id"],
        url: map["url"].toString(),
      );
}
// settings sql data base for search engine