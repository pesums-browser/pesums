import 'dart:io';
import 'package:pesums/Private_Tabs/privatemodeloTabs.dart';
import 'package:sqflite/sqflite.dart';
import 'dart:math';
import 'package:path_provider/path_provider.dart';
// ignore_for_file: file_names

class PrivateTabsDatabase {
  int? id;
  static final PrivateTabsDatabase _myDatabase = PrivateTabsDatabase._privateConstructor();

  PrivateTabsDatabase._privateConstructor();

  static late Database _database;
  factory PrivateTabsDatabase() {
    return _myDatabase;
  }
  final String tableName = 'privatetabs';
  final String columnId = 'id';
  final String columnName = 'name';
  final String columnLoadedpage = 'loadedpage';
  final String columnUrl = 'url';
  final String columnFavico = 'favico';

  initializeDatabase() async {
    Directory directory = await getApplicationDocumentsDirectory();
    String path = '${directory.path}/privatetabs.db';
    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
            'CREATE TABLE $tableName ($columnId INTEGER PRIMARY KEY AUTOINCREMENT, $columnLoadedpage TEXT, $columnName TEXT, $columnUrl TEXT, $columnFavico TEXT)');
      },
    );
  }

  Future<List<Map<String, Object?>>> getEmpList() async {
    List<Map<String, Object?>> result =
        await _database.query(tableName, orderBy: columnName);
    return result;
  }

  Future<int> insertEmp() async {
    var result =
        await _database.rawQuery('SELECT MAX($columnId) FROM $tableName');
    int maxId = result[0]['MAX($columnId)'] as int? ?? 0;

    PrivateTabsmd newTabsms = PrivateTabsmd(
        id: maxId + 1,
        tabsName: 'New Tab :${generateRandomNumber()}',
        tabsUrl: 'https://www.google.com/${generateRandomNumber()}',
        favico: "ll",
        tabsLoadedpage: 'xyz');
    int rowsInserted = await _database.insert(tableName, newTabsms.toMap());

    return rowsInserted;
  }

  Future<int> updateEmp(PrivateTabsmd tabsms) async {
    //
    int rowsUpdated = await _database.update(tableName, tabsms.toMap(),
        where: '$columnId= ?', whereArgs: [tabsms.id]);
    return rowsUpdated;
  }

  Future<int> deleteEmp(PrivateTabsmd tabsms) async {
    int rowsDeleted = await _database
        .delete(tableName, where: '$columnId = ?', whereArgs: [tabsms.id]);
    await _database.transaction((txn) async {
      await txn.execute(
          'UPDATE $tableName SET $columnId = $columnId - 1 WHERE $columnId > ?',
          [tabsms.id]);
    });

    return rowsDeleted;
  }

  Future<int> countEmp() async {
    List<Map<String, Object?>> result =
        await _database.rawQuery('SELECT COUNT(*) FROM $tableName');
    int count = Sqflite.firstIntValue(result) ?? 0;
    return count;
  }

  Future<int> updateTab(PrivateTabsmd tabsms) async {
    final db = _database;
    return await db.update(
      'tabs_table', 
      tabsms.toMap(),
      where: "id = ?", 
      whereArgs: [tabsms.id], 
    );
  }

  Future<bool> isTabsmsExists(String name) async {
    if (!_database.isOpen) {
      await initializeDatabase();
    }

    // Query to check if the name already exists
    List<Map<String, Object?>> result = await _database.query(
      tableName,
      where: '$columnName = ?',
      whereArgs: [name],
    );

    return result.isNotEmpty;
  }

  Future<int> deleteAll() async {
    await _database.execute('DELETE FROM $tableName');
    await _database
        .execute('UPDATE SQLITE_SEQUENCE SET seq = 0 WHERE name="$tableName"');
    return 0;
  }

  Future<int> deleteTabsWithUrlEndingWithNumbers() async {
    try {
      List<Map<String, dynamic>> rows =
          await _database.rawQuery('SELECT * FROM $tableName');
      int rowsDeleted = 0;
      for (var row in rows) {
        String url = row[columnUrl];
        if (RegExp(r'/\d+$').hasMatch(url)) {
          await _database
              .rawDelete('DELETE FROM $tableName WHERE $columnUrl = ?', [url]);
          rowsDeleted++;
        }
      }
      return rowsDeleted;
    } catch (e) {
      return 0;
    }
  }
}

int generateRandomNumber() {
  Random random = Random();
  return random.nextInt(1000000); 
}
