import 'dart:io';
import 'package:pesums/downloadfile/downloadingmodel.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';




class DownloadingDatabase {
  static final DownloadingDatabase _myDatabase = DownloadingDatabase._privateConstructor();

  // private constructor
  DownloadingDatabase._privateConstructor();

  // databse
  static late Database _database;
  //
  factory DownloadingDatabase() {
    return _myDatabase;
  }
   final String tableName = 'dfd';
  final String columnId = 'id';
  final String columnFileName = 'fileName';
  final String columnFileHost = 'fileHost';
  final String columnFileSize = 'fileSize';
  final String columnFileProgress = 'fileProgress';
  final String columnFileDownloadedSize = 'fileDownloadedSize';
  final String columnFilePath = 'filePath';
  final String columnIsDownloaded = 'isDownloaded';
  final String columnIsPaused = 'isPaused';

  //
  // init database
  initializeDatabase() async {
    // Get path where to store database
    Directory directory = await getApplicationDocumentsDirectory();
    // path
    String path = '${directory.path}downloadedfiles.db';
    // create Database
    _database = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        //
         await db.execute('''
          CREATE TABLE $tableName (
            $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
            $columnFileName TEXT NOT NULL,
            $columnFileHost TEXT NOT NULL,
            $columnFileProgress INTEGER NOT NULL,
            $columnFileDownloadedSize TEXT NOT NULL,
            $columnIsPaused INTEGER NOT NULL,
            $columnFileSize TEXT NOT NULL,
            $columnFilePath TEXT NOT NULL,
            $columnIsDownloaded INTEGER NOT NULL
          )
        ''');
        //
      },
    );
  }


  // CRUD
  // Read
  Future<List<Map<String, Object?>>> getEmpList() async {
    //
    // List<Map<String, Object?>> result = await _database.rawQuery('SELECT * FROM $tableName');
    List<Map<String, Object?>> result =
        await _database.query(tableName, orderBy: columnFileName);
    return result;
    //
  }

  // var rowsInserted;
  // Insert
  
  Future<int> insertEmp(DownloadingFileModel dfm) async {
      int rowsInserted = await _database.insert(tableName, dfm.toMap());
      return rowsInserted;
    
      
    //
  }

  // Update
  Future<int> updateEmp(DownloadingFileModel dfm) async {
    //
    int rowsUpdated = await _database.update(tableName, dfm.toMap(),
        where: '$columnId= ?', whereArgs: [dfm.id]);
    return rowsUpdated;
    //
  }

  // Delete
  Future<int> deleteEmp(DownloadingFileModel dfm) async {
    //
    int rowsDeleted = await _database
        .delete(tableName, where: '$columnId= ?', whereArgs: [dfm.id]);
    return rowsDeleted;
    //
  }

  // Count
  Future<int> countEmp() async {
    //
    List<Map<String, Object?>> result =
        await _database.rawQuery('SELECT COUNT(*) FROM $tableName');
    int count = Sqflite.firstIntValue(result) ?? 0;
    return count;
    //
  }

  Future<int> deleteAll() async {
  int rowsDeleted = await _database.delete(tableName);
  return rowsDeleted;
}





Future<bool> isDownloadingFileModelExists(String bkmkDesignation) async {
  if (!_database.isOpen) {
    await initializeDatabase();
  }

  List<Map<String, Object?>> result = await _database.query(
    'bkmk', // assuming your table name is 'bkmk'
    where: 'bkmkDesignation = ?',
    whereArgs: [bkmkDesignation],
  );

  return result.isNotEmpty;
}
}





