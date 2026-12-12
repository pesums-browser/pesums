import 'package:sqflite/sqflite.dart';

class ShieldSettingsx {
  static final ShieldSettingsx _instance = ShieldSettingsx._internal();
  factory ShieldSettingsx() => _instance;
  ShieldSettingsx._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await openDatabase(
      'pesumsshieldsettings.db',
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE pesumsshieldsettings (
            id INTEGER PRIMARY KEY,
            blockfingerprinting INTEGER,
            viewBlockingTrackersandads INTEGER,
            forgetMeWhenICloseThisSite INTEGER,
            blockScript INTEGER,
            adsAndTrackersSelectingValue INTEGER,
            dekstop INTEGER,
            pesumsSHIELD INTEGER,
            cookiesSelectingValue INTEGER, 
          );
        ''');
        // Insert default values
        await db.insert('pesumsshieldsettings', {
          'id': 1,
          'blockfingerprinting': 0,
          'viewBlockingTrackersandads': 0,
          'forgetMeWhenICloseThisSite': 0,
          'blockScript': 0,
          'adsAndTrackersSelectingValue': 2,
          'dekstop': 0,
          'pesumsSHIELD': 0,
          'cookiesSelectingValue': 2,
          
        });
      },
    );
    return _database!;
  }
  
  Future<void> updateblockfingerprinting(int value) async {
    final db = await database;
    await db.update(
      'pesumsshieldsettings',
      {'blockfingerprinting': value},
      where: 'id = 1',
    );
  }

  Future<int?> getblockfingerprinting() async {
    final db = await database;
    final result = await db.query(
      'pesumsshieldsettings',
      where: 'id = 1',
    );
    return result.isEmpty ? null : result.first['blockfingerprinting'] as int?;
  }

  Future<void> updateviewBlockingTrackersandads(int value) async {
    final db = await database;
    await db.update(
      'pesumsshieldsettings',
      {'viewBlockingTrackersandads': value},
      where: 'id = 1',
    );
  }

  Future<int?> getviewBlockingTrackersandads() async {
    final db = await database;
    final result = await db.query(
      'pesumsshieldsettings',
      where: 'id = 1',
    );
    return result.isEmpty ? null : result.first['viewBlockingTrackersandads'] as int?;
  }

  Future<void> updateforgetMeWhenICloseThisSite(int value) async {
    final db = await database;
    await db.update(
      'pesumsshieldsettings',
      {'forgetMeWhenICloseThisSite': value},
      where: 'id = 1',
    );
  }

  Future<int?> getforgetMeWhenICloseThisSite() async {
    final db = await database;
    final result = await db.query(
      'pesumsshieldsettings',
      where: 'id = 1',
    );
    return result.isEmpty ? null : result.first['forgetMeWhenICloseThisSite'] as int?;
  }

  Future<void> updateblockScript(int value) async {
    final db = await database;
    await db.update(
      'pesumsshieldsettings',
      {'blockScript': value},
      where: 'id = 1',
    );
  }

  Future<int?> getblockScript() async {
    final db = await database;
    final result = await db.query(
      'pesumsshieldsettings',
      where: 'id = 1',
    );
    return result.isEmpty ? null : result.first['blockScript'] as int?;
  }

  Future<void> updateadsAndTrackersSelectingValue(int value) async {
    final db = await database;
    await db.update(
      'pesumsshieldsettings',
      {'adsAndTrackersSelectingValue': value},
      where: 'id = 1',
    );
  }

  Future<int?> getadsAndTrackersSelectingValue() async {
    final db = await database;
    final result = await db.query(
      'pesumsshieldsettings',
      where: 'id = 1',
    );
    return result.isEmpty ? null : result.first['adsAndTrackersSelectingValue'] as int?;
  }

  Future<void> updatedekstop(int value) async {
    final db = await database;
    await db.update(
      'pesumsshieldsettings',
      {'dekstop': value},
      where: 'id = 1',
    );
  }

  Future<int?> getdekstop() async {
    final db = await database;
    final result = await db.query(
      'pesumsshieldsettings',
      where: 'id = 1',
    );
    return result.isEmpty ? null : result.first['dekstop'] as int?;
  }

  Future<void> updatepesumsSHIELD(int value) async {
    final db = await database;
    await db.update(
      'pesumsshieldsettings',
      {'pesumsSHIELD': value},
      where: 'id = 1',
    );
  }

  Future<int?> getpesumsSHIELD() async {
    final db = await database;
    final result = await db.query(
      'pesumsshieldsettings',
      where: 'id = 1',
    );
    return result.isEmpty ? null : result.first['pesumsSHIELD'] as int?;
  }

  Future<void> updatecookiesSelectingValue(int value) async {
    final db = await database;
    await db.update(
      'pesumsshieldsettings',
      {'cookiesSelectingValue': value},
      where: 'id = 1',
    );
  }

  Future<int?> getcookiesSelectingValue() async {
    final db = await database;
    final result = await db.query(
      'pesumsshieldsettings',
      where: 'id = 1',
    );
    return result.isEmpty ? null : result.first['cookiesSelectingValue'] as int?;
  }
}

// sql db of shield settings 