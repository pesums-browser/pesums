// ignore_for_file: unused_field

import 'package:get/get.dart';
import 'package:pesums/AppLangChangFung/applangchangfund.dart';
import 'package:sqflite/sqflite.dart';

class PAS extends GetxController {


  LanguageManager get languageManager => Get.find<LanguageManager>();

  bool history      = true;
  bool downloading  = true;
  bool tabs         = true;
  bool bookmark     = true;
  bool recentsearch = true;

  bool _settingsLoaded = false;

  // static final PAS _instance = PAS._internal();
  // factory PAS() => _instance;
  // PAS._internal();

  static Database? _database;

  @override
  void onInit() {
    super.onInit();
    // fire and forget is fine here — UI uses defaults until loaded
    loadSafe();
  }

  Future<void> loadSafe() async {
    try {
      final settings = await getAllSettings();
      if (settings.isNotEmpty) {
        history      = settings['history']      == 1;
        downloading  = settings['downloading']  == 1;
        tabs         = settings['tabs']         == 1;
        bookmark     = settings['bookmark']     == 1;
        recentsearch = settings['recentsearch'] == 1;
      }
      _settingsLoaded = true;
      update(); // notify GetX listeners
    } catch (e) {
      // defaults remain true — app works, just not personalized
      print('!! PAS.loadSafe failed: $e');
    }
  }

  // ── DB ───────────────────────────────────────────────────────────────────────
  Future<Database> get database async {
    if (_database != null && _database!.isOpen) return _database!;
    _database = await openDatabase(
      'amazingSPiderman.db',
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE amazingSPiderman (
            id INTEGER PRIMARY KEY,
            history INTEGER,
            downloading INTEGER,
            tabs INTEGER,
            recentsearch INTEGER,
            bookmark INTEGER
          )
        ''');
        await db.insert('amazingSPiderman', {
          'id': 1,
          'history': 1,
          'downloading': 1,
          'tabs': 1,
          'recentsearch': 1,
          'bookmark': 1,
        });
      },
    );
    return _database!;
  }

  Future<Map<String, Object?>> getAllSettings() async {
    final db = await database;
    final result = await db.query('amazingSPiderman', where: 'id = 1');
    return result.isNotEmpty ? result.first : {};
  }

  // ── Updates ──────────────────────────────────────────────────────────────────
  Future<void> updatehistory(bool value) async {
    history = value;
    final db = await database;
    await db.update('amazingSPiderman', {'history': value ? 1 : 0}, where: 'id = 1');
    update();
  }

  Future<void> updatedownloading(bool value) async {
    downloading = value;
    final db = await database;
    await db.update('amazingSPiderman', {'downloading': value ? 1 : 0}, where: 'id = 1');
    update();
  }

  Future<void> updatetabs(bool value) async {
    tabs = value;
    final db = await database;
    await db.update('amazingSPiderman', {'tabs': value ? 1 : 0}, where: 'id = 1');
    update();
  }

  Future<void> updatebookmark(bool value) async {
    bookmark = value;
    final db = await database;
    await db.update('amazingSPiderman', {'bookmark': value ? 1 : 0}, where: 'id = 1');
    update();
  }

  Future<void> updaterecentsearch(bool value) async {
    recentsearch = value;
    final db = await database;
    await db.update('amazingSPiderman', {'recentsearch': value ? 1 : 0}, where: 'id = 1');
    update();
  }

  // ── Getters (sync — use cached values, not DB round trips) ──────────────────
  Future<bool> gethistory()      async => history;
  Future<bool> getdownloading()  async => downloading;
  Future<bool> gettabs()         async => tabs;
  Future<bool> getbookmark()     async => bookmark;
  Future<bool> getrecentsearch() async => recentsearch;
}