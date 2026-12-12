// ignore_for_file: avoid_print

import 'dart:io';
import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'dart:math';
import 'package:path_provider/path_provider.dart';

class PerfectDownloader extends GetxController {

  int? id;
  static final PerfectDownloader _myDatabase =
      PerfectDownloader._privateConstructor();

  PerfectDownloader._privateConstructor();

  static late Database _database;

  factory PerfectDownloader() {
    return _myDatabase;
  }

  final String tableName = 'perder';
  final String columnId = 'id';
  final String columnFileName = 'filename';
  final String columnProgress = 'progress';
  final String columnUrl = 'url';
  final String columnFileSize = 'filesize';
  final String columnLeftTime = 'lefttime';
  final String columnFilePath = 'filepath';
  final String columnDownloadedSize = 'dowloadedsize';
  final String columnPause = 'pause';
  final String columnResume = 'resume';
  final String columnCancle = 'cancle';
  final String columnRetry = 'retry';
  final String columnTaskId = 'taskid';
  // ── NEW: persists the real content:// URI MediaStore returns once a
  //         download completes. filepath stays the pretty display string
  //         (e.g. /storage/emulated/0/Download/name.mp4) — this column
  //         holds the actual usable address for future file-open/share work.
  final String columnFinalUri = 'finaluri';

  bool _initialized = false;

  Future<void> initializeDatabase() async {
    if (_initialized) return; // guard: only open once per app session
    try {
      Directory directory = await getApplicationDocumentsDirectory();
      String path = '${directory.path}/pesumsdownloades.db';
      _database = await openDatabase(
        path,
        version: 4, // bumped to 4: adds finaluri column
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE $tableName (
              $columnId       INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
              $columnProgress REAL    NOT NULL DEFAULT 0.0,
              $columnFileName TEXT    NOT NULL,
              $columnLeftTime TEXT    NOT NULL DEFAULT 'Estimating...',
              $columnUrl      TEXT    NOT NULL,
              $columnFileSize TEXT    NOT NULL DEFAULT 'Calculating...',
              $columnFilePath TEXT    NOT NULL DEFAULT '',
              $columnDownloadedSize TEXT NOT NULL DEFAULT '0 bytes',
              $columnPause    INTEGER NOT NULL DEFAULT 0,
              $columnResume   INTEGER NOT NULL DEFAULT 0,
              $columnCancle   INTEGER NOT NULL DEFAULT 0,
              $columnRetry    INTEGER NOT NULL DEFAULT 0,
              $columnTaskId   TEXT    NOT NULL DEFAULT '',
              $columnFinalUri TEXT    NOT NULL DEFAULT ''
            )
          ''');
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          // ── v1 → v2: added lefttime ─────────────────────────────────
          if (oldVersion < 2) {
            await _safeAddColumn(
                db, tableName, columnLeftTime, "TEXT NOT NULL DEFAULT 'Estimating...'");
          }
          // ── v2 → v3: added taskid ────────────────────────────────────
          if (oldVersion < 3) {
            await _safeAddColumn(
                db, tableName, columnTaskId, "TEXT NOT NULL DEFAULT ''");
          }
          // ── v3 → v4: added finaluri ───────────────────────────────────
          if (oldVersion < 4) {
            await _safeAddColumn(
                db, tableName, columnFinalUri, "TEXT NOT NULL DEFAULT ''");
          }
        },
      );
      _initialized = true;
    } catch (e) {
      print('Error initializing database: $e');
      _initialized = false;
      rethrow;
    }
  }

  // Safe column addition — won't crash if column already exists
  Future<void> _safeAddColumn(
      Database db, String table, String column, String definition) async {
    try {
      await db.execute('ALTER TABLE $table ADD COLUMN $column $definition');
    } catch (e) {
      print('Column $column may already exist: $e');
    }
  }

  Future<List<Map<String, Object?>>> getEmpList() async {
    try {
      return await _database.query(tableName, orderBy: '$columnId ASC');
    } catch (e) {
      print('Error getting emp list: $e');
      return [];
    }
  }

  Future<int> insertEmpWithModel(DownloadingModel model) async {
    try {
      return await _database.insert(tableName, model.toMap());
    } catch (e) {
      print('Error inserting model: $e');
      return 0;
    }
  }

  Future<int> updateEmp(DownloadingModel model) async {
    try {
      if (model.id == null || model.url == "about:blank") return 0;
      return await _database.update(
        tableName,
        model.toMap(),
        where: '$columnId = ?',
        whereArgs: [model.id],
      );
    } catch (e) {
      print('Error updating emp: $e');
      return 0;
    }
  }

  // ── update only the taskId for an existing row ───────────────
  Future<void> updateTaskId(int modelId, String taskId) async {
    try {
      await _database.update(
        tableName,
        {columnTaskId: taskId},
        where: '$columnId = ?',
        whereArgs: [modelId],
      );
    } catch (e) {
      print('Error updating taskId: $e');
    }
  }

  Future<int> deleteEmp(DownloadingModel model) async {
    try {
      return await _database.delete(
        tableName,
        where: '$columnId = ?',
        whereArgs: [model.id],
      );
    } catch (e) {
      print('Error deleting emp: $e');
      return 0;
    }
  }

  Future<bool> isDownloadingModelExists(String fileName) async {
    try {
      if (!_database.isOpen) await initializeDatabase();
      final result = await _database.query(
        tableName,
        where: '$columnFileName = ?',
        whereArgs: [fileName],
      );
      return result.isNotEmpty;
    } catch (e) {
      print('Error checking model exists: $e');
      return false;
    }
  }

  Future<int> countEmp() async {
    try {
      List<Map<String, Object?>> result =
          await _database.rawQuery('SELECT COUNT(*) FROM $tableName');
      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      print('Error counting emp: $e');
      return 0;
    }
  }

  Future<int> deleteAll() async {
    try {
      await _database.execute('DELETE FROM $tableName');
      await _database.execute(
          'UPDATE SQLITE_SEQUENCE SET seq = 0 WHERE name="$tableName"');
      return 0;
    } catch (e) {
      print('Error deleting all: $e');
      return -1;
    }
  }
}

// ── DownloadingModel ──────────────────────────────────────────────────────

class DownloadingModel {
  final int? id;
  final String fileName;
  final double progress;
  final String url;
  final String fileSize;
  final String leftTime;
  final String filePath; // display-only pretty path, e.g. /storage/emulated/0/Download/name.mp4
  final String downloadedSize;
  final int pause;
  final int resume;
  final int cancle;
  final int retry;
  final String taskId;
  final String finalUri; // real content:// URI from MediaStore, set on completion
  final int canResume;

  const DownloadingModel({
    this.id,
    required this.fileName,
    required this.progress,
    required this.url,
    required this.fileSize,
    required this.leftTime,
    required this.filePath,
    required this.downloadedSize,
    required this.pause,
    required this.resume,
    required this.cancle,
    required this.retry,
    this.taskId = '',
    this.finalUri = '',
    this.canResume = 1,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'filename': fileName,
        'progress': progress,
        'url': url,
        'filesize': fileSize,
        'lefttime': leftTime,
        'filepath': filePath,
        'dowloadedsize': downloadedSize,
        'pause': pause,
        'resume': resume,
        'cancle': cancle,
        'retry': retry,
        'taskid': taskId,
        'finaluri': finalUri,
      };

  factory DownloadingModel.toEmp(Map<String, dynamic> map) => DownloadingModel(
        id: map['id'] as int?,
        fileName: (map['filename'] ?? '').toString(),
        progress: (map['progress'] as num?)?.toDouble() ?? 0.0,
        url: (map['url'] ?? '').toString(),
        fileSize: (map['filesize'] ?? 'Calculating...').toString(),
        leftTime: (map['lefttime'] ?? 'Estimating...').toString(),
        filePath: (map['filepath'] ?? '').toString(),
        downloadedSize: (map['dowloadedsize'] ?? '0 bytes').toString(),
        pause: (map['pause'] as int?) ?? 0,
        resume: (map['resume'] as int?) ?? 0,
        cancle: (map['cancle'] as int?) ?? 0,
        retry: (map['retry'] as int?) ?? 0,
        taskId: (map['taskid'] ?? '').toString(),
        finalUri: (map['finaluri'] ?? '').toString(),
      );

  DownloadingModel copyWith({
    int? id,
    String? fileName,
    double? progress,
    String? url,
    String? fileSize,
    String? leftTime,
    String? filePath,
    String? downloadedSize,
    int? pause,
    int? resume,
    int? cancle,
    int? retry,
    String? taskId,
    String? finalUri,
  }) =>
      DownloadingModel(
        id: id ?? this.id,
        fileName: fileName ?? this.fileName,
        progress: progress ?? this.progress,
        url: url ?? this.url,
        fileSize: fileSize ?? this.fileSize,
        leftTime: leftTime ?? this.leftTime,
        filePath: filePath ?? this.filePath,
        downloadedSize: downloadedSize ?? this.downloadedSize,
        pause: pause ?? this.pause,
        resume: resume ?? this.resume,
        cancle: cancle ?? this.cancle,
        retry: retry ?? this.retry,
        taskId: taskId ?? this.taskId,
        finalUri: finalUri ?? this.finalUri,
      );
}

int generateRandomNumber() {
  return Random().nextInt(1000000);
}