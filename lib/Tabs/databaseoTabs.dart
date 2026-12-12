// ignore_for_file: file_names, unnecessary_import

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:pesums/achilles/achilles.dart';
import 'package:pesums/main_browser_pesums/logics/logicscodesdb.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:math';
import 'package:path_provider/path_provider.dart';
import 'package:synchronized/synchronized.dart';

final ShieldSettings shieldSettings = Get.find();
final Achilles achilles = Get.find();

class Tabsms {
  int? id;
  String? tabsName;
  String? tabsUrl;
  Uint8List? favico;
  Uint8List? tabsLoadedpage;
  int? tabKey;

  Tabsms({
    this.id,
    this.tabsName,
    this.tabsUrl,
    this.favico,
    this.tabsLoadedpage,
    this.tabKey,
  });

  /// Full map — used for updates where id is needed in the where-matched row.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': tabsName,
      'url': tabsUrl,
      'favico': favico,
      'loadedpage': tabsLoadedpage,
      'tabkey': tabKey,
    };
  }

  /// Insert-only map — deliberately omits 'id' so SQLite's AUTOINCREMENT
  /// always assigns it. Never relies on a null value being handled correctly.
  Map<String, dynamic> toInsertMap() {
    return {
      'name': tabsName,
      'url': tabsUrl,
      'favico': favico,
      'loadedpage': tabsLoadedpage,
      'tabkey': tabKey,
    };
  }

  factory Tabsms.fromMap(Map<String, dynamic> map) {
    return Tabsms(
      id: map['id'] as int?,
      tabsName: map['name'] as String?,
      tabsUrl: map['url'] as String?,
      favico: map['favico'] as Uint8List?,
      tabsLoadedpage: map['loadedpage'] as Uint8List?,
      tabKey:
          map['tabkey'] != null ? int.tryParse(map['tabkey'].toString()) : null,
    );
  }
}

class TabsDatabase {
  static final TabsDatabase _myDatabase = TabsDatabase._privateConstructor();

  TabsDatabase._privateConstructor();
  static final Lock lock = Lock();

  static Database? _database;
  factory TabsDatabase() {
    return _myDatabase;
  }

  final String tableName = 'tabs';
  final String columnId = 'id';
  final String columnName = 'name';
  final String columnLoadedpage = 'loadedpage';
  final String columnUrl = 'url';
  final String columnFavico = 'favico';

    // ===== PRIVACY: encrypted tabs database (replaces old initializeDatabase) =====
  static const String _encDbName = 'z6r2p9c4vb7m1x8k5q3j.db';
  static const String _encKeyName = 'tk8w3n5';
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
        await db.execute('''
          CREATE TABLE $tableName (
            $columnId INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
            $columnLoadedpage BLOB,
            $columnName TEXT NOT NULL,
            $columnUrl TEXT NOT NULL,
            $columnFavico BLOB,
            tabkey TEXT
          )
        ''');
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

      await _importOldPlainTabs(db, dir.path);
      _database = db; // only now can the rest of the app use it
    } catch (e) {
      print('Error initializing database: $e');
      // Never fall back to an unencrypted file: memory-only for this run.
      _database = await _openDb(inMemoryDatabasePath);
    }
  }

  // One time: copy the old unencrypted tabs (same ids and tabkeys) into the
  // encrypted DB, then delete the old file.
  Future<void> _importOldPlainTabs(Database db, String dirPath) async {
    final oldPath = '$dirPath/fspdsh.db';
    if (await File(oldPath).exists()) {
      try {
        var allCopied = true;
        final old = await openDatabase(oldPath); // no password = old plain file
        try {
          final ids = await old.query(tableName, columns: [columnId]);
          for (final idRow in ids) {
            final id = idRow[columnId];
            Map<String, Object?>? row;
            try {
              row = (await old.query(tableName,
                      where: '$columnId = ?', whereArgs: [id]))
                  .first;
            } catch (_) {
              // very big page snapshot: keep the tab, drop only the snapshot
              try {
                row = (await old.query(tableName,
                        columns: [columnId, columnName, columnUrl, columnFavico, 'tabkey'],
                        where: '$columnId = ?',
                        whereArgs: [id]))
                    .first;
              } catch (_) {}
            }
            if (row == null) {
              allCopied = false;
              continue;
            }
            try {
              await db.insert(
                tableName,
                {
                  columnId: row[columnId],
                  columnLoadedpage: row[columnLoadedpage],
                  columnName: row[columnName],
                  columnUrl: row[columnUrl],
                  columnFavico: row[columnFavico],
                  'tabkey': row['tabkey'],
                },
                conflictAlgorithm: ConflictAlgorithm.ignore,
              );
            } catch (_) {
              allCopied = false;
            }
          }
        } finally {
          await old.close();
        }
        if (allCopied) await _deleteDbFiles(oldPath);
      } catch (e) {
        print('Tabs move failed, will retry next launch: $e');
      }
    }
    await _deleteDbFiles('$dirPath/ftefdb.db'); // old unencrypted fallback file
  }
  // ===== end of privacy block =====
  Future<void> close() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
    }
  }

  Future<int> updateTabKey(int id, String key) async {
    return await safeExecute(() async {
      return await _database!.update(
        tableName,
        {'tabkey': key},
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  Future<int> resetTabToEmpty(int id) async {
    return await safeExecute(() async {
      return await _database!.update(
        tableName,
        {
          'name': 'New Tab ${generateRandomNumber()}',
          'url': 'New Tab/${generateRandomNumber()}',
          'loadedpage': null,
          'favico': null,
          // tabkey intentionally untouched — identity stays
        },
        where: '$columnId = ?',
        whereArgs: [id],
      );
    });
  }

  Future<T> safeExecute<T>(
    Future<T> Function() task, {
    int retries = 10,
    Duration delay = const Duration(milliseconds: 30),
  }) async {
    if (_database == null || !_database!.isOpen) {
      await initializeDatabase();
    }

    for (int i = 0; i < retries; i++) {
      try {
        return await lock.synchronized(() => task());
      } catch (e) {
        final msg = e.toString().toLowerCase();
        if (msg.contains('locked')) {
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
      () => _database!.query(tableName, orderBy: '$columnId DESC'),
    );
  }

  /// Single source of truth for row count — countEmp() delegates to this.
  Future<int> countRows() async {
    final result = await safeExecute(
      () => _database!.rawQuery('SELECT COUNT(*) FROM $tableName'),
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> countEmp() => countRows();

  /// Still exposed for any external callers that genuinely need MAX(id)
  /// (e.g. diagnostics). Not used internally for tab-selection logic anymore —
  /// insertEmp()'s own return value is the only safe source for that.
  Future<int> getMaxId() async {
    return await safeExecute(() async {
      var result =
          await _database!.rawQuery('SELECT MAX($columnId) FROM $tableName');
      int maxId = result[0]['MAX($columnId)'] as int? ?? 0;
      return maxId;
    });
  }

  /// Shared guard: true if this URL is safe to persist as a real tab URL.
  /// Rejects blank/empty, data: URIs (any subtype/case), about:blank variants,
  /// javascript:, blob:, and anything that isn't a parseable http(s) URL —
  /// while still allowing your internal "New Tab/<id>" placeholder scheme.
  bool isPersistableTabUrl(String? rawUrl) {
    if (rawUrl == null) return false;

    final url = rawUrl.trim();
    if (url.isEmpty) return false;

    final lower = url.toLowerCase();

    if (lower == 'null') return false;
    if (lower.startsWith('file:///')) return true;
    if (lower.startsWith('data:')) return false;
    if (lower.startsWith('javascript:')) return false;
    if (lower.startsWith('blob:')) return false;
    if (lower == 'about:blank') return false;
    if (lower.startsWith('about:blank#')) return false;
    if (lower.startsWith('about:blank?')) return false;

    if (url.startsWith('New Tab/')) return true;

    final parsed = Uri.tryParse(url);
    if (parsed == null) return false;
    if (!(parsed.isScheme('HTTP') || parsed.isScheme('HTTPS'))) return false;
    if (parsed.host.isEmpty) return false;

    return true;
  }

  Future<int> insertEmp({required int tabKey}) async {
    shieldSettings.search = false;
    achilles.currentUrl.value = '';
    print('[deeplink] its just open an tab not related to deep link at all');
    return await safeExecute(() async {
      Tabsms newTabsms = Tabsms(
        tabsName: 'New Tab ${generateRandomNumber()}',
        tabsUrl: 'New Tab/${generateRandomNumber()}',
        tabKey: tabKey,
        favico: null,
        tabsLoadedpage: null,
      );

      // insert() returns the real new row id — no separate query needed.
      return await _database!.insert(tableName, newTabsms.toInsertMap());
    });
  }

  Future<int> updateEmp(Tabsms tabsms) async {
    return await safeExecute(() async {
      if (!isPersistableTabUrl(tabsms.tabsUrl)) return 0;

      final map = tabsms.toMap();
      map.remove('tabkey');
      map.remove('id');
      return await _database!.update(
        tableName,
        map,
        where: '$columnId = ?',
        whereArgs: [tabsms.id],
      );
    });
  }

  /// No manual id-renumbering. AUTOINCREMENT guarantees unique ids; gaps
  /// after delete are normal and don't break anything that orders by id.
  /// Renumbering used to silently reassign every later tab's id, which could
  /// desync any code holding onto an id across a delete.
  Future<int> deleteEmp(Tabsms tabsms) async {
    return await safeExecute(() async {
      return await _database!.delete(
        tableName,
        where: '$columnId = ?',
        whereArgs: [tabsms.id],
      );
    });
  }

  Future<int> updateTab(Tabsms tabsms) async {
    return await safeExecute(() async {
      return await _database!.update(
        tableName,
        {
          'name': tabsms.tabsName,
          'url': tabsms.tabsUrl,
          'loadedpage': tabsms.tabsLoadedpage,
          'favico': tabsms.favico,
        },
        where: "id = ?",
        whereArgs: [tabsms.id],
      );
    });
  }

  Future<bool> isTabsmsExists(String name) async {
    return await safeExecute(() async {
      if (!_database!.isOpen) {
        await initializeDatabase();
      }
      List<Map<String, Object?>> result = await _database!.query(
        tableName,
        where: '$columnName = ?',
        whereArgs: [name],
      );
      return result.isNotEmpty;
    });
  }

  Future<int> deleteAll() async {
    return await safeExecute(() async {
      await _database!.transaction((txn) async {
        await txn.execute('DELETE FROM $tableName');
        await txn.execute(
            'UPDATE SQLITE_SEQUENCE SET seq = 0 WHERE name="$tableName"');
      });
      return 0;
    });
  }

  /// Wrapped in a transaction — atomic, and far faster than individual
  /// rawDelete calls for each row when there are many cache tabs to clear.
  Future<int> deleteTabsWithUrlEndingWithNumbers() async {
    return await safeExecute(() async {
      try {
        List<Map<String, dynamic>> rows =
            await _database!.rawQuery('SELECT * FROM $tableName');

        final maxId = rows.fold<int>(
            0,
            (prev, row) =>
                (row[columnId] as int) > prev ? row[columnId] as int : prev);

        final activeCl = shieldSettings.cl.value;

        final cacheTabs = rows.where((row) {
          String url = row[columnUrl] as String;
          return RegExp(r'/\d+$').hasMatch(url);
        }).toList();

        if (cacheTabs.isEmpty) return 0;

        final maxIdIsCache =
            cacheTabs.any((row) => (row[columnId] as int) == maxId);

        final idsToDelete = <int>[];
        for (var row in cacheTabs) {
          final rowId = row[columnId] as int;
          if (maxIdIsCache && rowId == maxId) continue; // keep newest cache tab
          if (rowId == activeCl) continue; // keep the active tab
          idsToDelete.add(rowId);
        }

        if (idsToDelete.isEmpty) return 0;

        await _database!.transaction((txn) async {
          for (final id in idsToDelete) {
            await txn
                .delete(tableName, where: '$columnId = ?', whereArgs: [id]);
          }
        });

        return idsToDelete.length;
      } catch (e) {
        return 0;
      }
    });
  }
}

int generateRandomNumber() {
  Random random = Random();
  return random.nextInt(1000000);
}

class TabsmsController extends GetxController {
  final TabsDatabase db = TabsDatabase();

  var pestabs = <Tabsms>[].obs;
  var count = 0.obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    getDataFromDb();
  }

  Future<void> getDataFromDb() async {
    final map = await db.getEmpList();
    final loaded = map.map((e) => Tabsms.fromMap(e)).toList();
    // db already orders by id DESC; this sort is now just a defensive
    // guarantee in case the query order ever changes.
    loaded.sort((a, b) => b.id!.compareTo(a.id!));

    if (loaded.length != pestabs.length) {
      pestabs.assignAll(loaded);
      pestabs.refresh();
      return;
    }

    bool changed = false;
    for (int i = 0; i < loaded.length; i++) {
      if (loaded[i].id != pestabs[i].id ||
          loaded[i].tabsName != pestabs[i].tabsName) {
        changed = true;
        break;
      }
    }

    if (changed) {
      pestabs.assignAll(loaded);
      pestabs.refresh();
    }
  }

  Future<void> resetCurrentTabToEmpty() async {
    final int targetId = shieldSettings.cl.value;

    final int rows = await db.resetTabToEmpty(targetId);
    print('RESET targetId=$targetId rowsChanged=$rows');

    await getDataFromDb();
    print('RESET tabs after reload=${pestabs.length}');

    shieldSettings.maxLength.value = pestabs.length;
    update();
  }

  /// newKey is generated once and passed straight into insertEmp() — never
  /// read back out of shared state inside the db task, so there's no window
  /// for a second concurrent addTab() to change it first.
  ///
  ///

  /// Deletes a tab using only its db id (the same value as shieldSettings.cl.value).
  /// It finds the Tabsms in pestabs and calls the existing deleteTab(),
  /// so the WebView disposal, DB delete and selection fix all still run.
  /// Deletes a tab using only its db id and does everything the tab-switcher
  /// onTap does: kills keepAlive + webKey + controller, deletes the tab,
  /// moves selection to the nearest tab and restores its block count.
  Future<void> deleteTabById(int id) async {
    if (pestabs.length == 1) {
      print(
          'PESUMS_DEBUG deleteTabById: only one tab left, not deleting id=$id');
      return;
    }

    Tabsms? target;
    int deletedTabIndex = -1;

    for (int i = 0; i < pestabs.length; i++) {
      if (pestabs[i].id == id) {
        target = pestabs[i];
        deletedTabIndex = i;
        break;
      }
    }

    if (target == null) {
      await getDataFromDb();
      for (int i = 0; i < pestabs.length; i++) {
        if (pestabs[i].id == id) {
          target = pestabs[i];
          deletedTabIndex = i;
          break;
        }
      }
    }

    if (target == null) {
      print(
          'PESUMS_DEBUG deleteTabById: no tab found with id=$id, nothing deleted');
      return;
    }

    final int currentlySelectedTabId = shieldSettings.cl.value;
    final int? deletedTabId = target.id;
    final int? deletedTabKey = target.tabKey;

    print('PESUMS_DEBUG deleteTabById: deleting tab id=$id');

    if (deletedTabKey != null) {
      final controllerToKill = shieldSettings.getController(deletedTabKey);
      final keepAliveToken = achilles.keepAliveMap[deletedTabKey.toString()];

      if (controllerToKill != null && keepAliveToken != null) {
        try {
          await InAppWebViewController.disposeKeepAlive(keepAliveToken);
          print('✅ disposeKeepAlive succeeded for tabKey $deletedTabKey');
        } catch (e, st) {
          print('⚠️ disposeKeepAlive failed for tab $deletedTabKey: $e\n$st');
        }
      } else {
        print(
            '⚠️ missing controller or keepAlive token for tabKey $deletedTabKey — cannot force teardown');
      }

      achilles.loadedKeys.remove(deletedTabKey);
      achilles.removeWebKey(deletedTabKey);
      shieldSettings.removeController(deletedTabKey);

      print(
          '🗑️ Killed keepAlive + webKey $deletedTabKey for tab $deletedTabId');
    }

    await deleteTab(target);

    shieldSettings.maxLength.value = pestabs.length;

    // deleted tab was NOT active: keep selection, just make sure it is valid
    if (deletedTabId != currentlySelectedTabId) {
      final currentTab = pestabs.firstWhere(
        (t) => t.id == currentlySelectedTabId,
        orElse: () => pestabs.first,
      );
      shieldSettings.cl.value = currentTab.id!;
      print('🔑 non-active tab deleted, cl stays at ${currentTab.id}');
      update();
      return;
    }

    // deleted tab WAS active: switch to nearest
    if (pestabs.isEmpty) {
      shieldSettings.textEditingController.text = '';
      achilles.about_blank = true;
      update();
      return;
    }

    final int targetIndex = (deletedTabIndex > 0 ? deletedTabIndex - 1 : 0)
        .clamp(0, pestabs.length - 1);
    final Tabsms targetTab = pestabs[targetIndex];
    shieldSettings.tabCurrentUrls.remove(targetTab);

    shieldSettings.cl.value = targetTab.id!;

    if (targetTab.tabKey != null && targetTab.tabKey != 0) {
      achilles.loadedKeys.add(targetTab.id!);
      achilles.restoreBlockCount(targetTab.id!);
      if (targetTab.tabsUrl.toString().startsWith('New Tab/')) {
        shieldSettings.textEditingController.text = '';
        achilles.about_blank = true;
        shieldSettings.userissearching = true;
        shieldSettings.focusNode.requestFocus();
      } else {
        shieldSettings.focusNode.unfocus();
        shieldSettings.search = true;
        achilles.about_blank = false;
        shieldSettings.userissearching = false;
        shieldSettings.textEditingController.text =
            targetTab.tabsUrl.toString();
      }
    } else {
      final String targetUrl =
          RegExp(r'/\d+$').hasMatch(targetTab.tabsUrl.toString())
              ? ""
              : targetTab.tabsUrl.toString();
      shieldSettings.loadUrl(targetUrl, shieldSettings.webViewController);
    }

    update();
  }

  String? _lastOpenedUrl;
  DateTime? _lastOpenedAt;

  Future<int> openTAB(String url) async {
    if (_lastOpenedUrl == url &&
        _lastOpenedAt != null &&
        DateTime.now().difference(_lastOpenedAt!) <
            const Duration(seconds: 2)) {
      print('[openTAB] duplicate call ignored for $url');
      return shieldSettings.cl.value;
    }
    _lastOpenedUrl = url;
    _lastOpenedAt = DateTime.now();

    final newId = await db.insertEmp(tabKey: 0);
    await getDataFromDb();
    shieldSettings.maxLength.value = pestabs.length;
    shieldSettings.cl.value = newId;
    achilles.loadedKeys.add(newId);
    ensureValidSelection();
    update();
    return newId;
  }

  Future<int> openTabFromShortcut(String url) async {
    if (_lastOpenedUrl == url &&
        _lastOpenedAt != null &&
        DateTime.now().difference(_lastOpenedAt!) <
            const Duration(seconds: 2)) {
      print('[openTabFromShortcut] duplicate call ignored for $url');
      return shieldSettings.cl.value;
    }
    _lastOpenedUrl = url;
    _lastOpenedAt = DateTime.now();

    final newId = await db.insertEmp(tabKey: 0);
    await getDataFromDb();
    shieldSettings.maxLength.value = pestabs.length;
    shieldSettings.cl.value = newId;
    shieldSettings.userissearching = false;
    achilles.loadedKeys.add(newId);
    ensureValidSelection();
    update();
    return newId;
  }

  Future<int> addTab() async {
    achilles.callbacks.value = false;
    final newKey = Random().nextInt(1001001);
    shieldSettings.runrn.value = newKey;
    final int newId = await db.insertEmp(tabKey: newKey);
    await getDataFromDb();
    achilles.about_blank = true;
    achilles.loadURLIFWEBISDEAD.value = '';
    achilles.currentUrl.value = '';
    achilles.currentUrl.value = shieldSettings
        .getTextController(
          int.parse(newId.toString()),
        )
        .text;
    shieldSettings.maxLength.value = pestabs.length;
    shieldSettings.getTextController(newId).text = '';
    shieldSettings.cl.value = newId;
    achilles.loadedKeys.add(newKey);
    ensureValidSelection();
    await shieldSettings.getId();
    update();
    return newId;
  }

  Future<void> initTabsDB() async {
    await db.initializeDatabase();
  }

  Future<void> loadFromDb() async {
    final map = await db.getEmpList();
    final loaded = map.map((e) => Tabsms.fromMap(e)).toList();
    loaded.sort((a, b) => b.id!.compareTo(a.id!));
    pestabs.assignAll(loaded);
    count.value = loaded.length;
    update();
  }

  /// Fixed: this used to discard the real count and return
  /// shieldSettings.cl.value (the selected tab's id) instead. Now returns
  /// the actual number of open tabs, matching the function name.
  Future<int> numberOFopenTabs() async {
    return await db.countEmp();
  }

  void ensureValidSelection() {
    final exists = pestabs.any((t) => t.id == shieldSettings.cl.value);
    if (!exists && pestabs.isNotEmpty) {
      shieldSettings.cl.value = pestabs[0].id!;
    }
  }

  Future<void> deleteTab(Tabsms tab) async {
    final bool wasActive = shieldSettings.cl.value == tab.id;

    // 1. Dispose the native WebView BEFORE touching DB/state.
    final int? tabKey = tab.tabKey;
    if (tabKey != null) {
      final controller = shieldSettings.getController(tabKey);
      if (controller != null) {
        try {
          controller
              .stopLoading(); // check if this is also non-Future in your version
          controller.dispose(isKeepAlive: false);
          print('✅ disposed controller for tabKey $tabKey');
        } catch (e, st) {
          print('⚠️ dispose failed for tab $tabKey: $e\n$st');
        }
      } else {
        print('⚠️ no controller found for tabKey $tabKey — nothing to dispose');
      }
      achilles.keepAliveMap.remove(tabKey.toString());
      achilles.loadedKeys.remove(tabKey);
      shieldSettings.removeController(tabKey);
    } else {
      print(
          '⚠️ deleteTab: tab.id=${tab.id} has null tabKey — skipping controller disposal');
    }

    // 2. Existing logic, unchanged
    await db.deleteEmp(tab);
    await getDataFromDb();

    if (wasActive) {
      if (pestabs.isNotEmpty) {
        shieldSettings.cl.value = pestabs[0].id!;
      } else {
        achilles.callbacks.value = false;

        await addTab();
        return;
      }
    }

    shieldSettings.maxLength.value = pestabs.length;
    ensureValidSelection();
    update();
  }

  /// Ensures cl.value always points at an id that actually exists in pestabs.
  /// Call this after any operation that could remove the currently selected tab.

  Future<void> updateTabKey(Tabsms tab) async {
    await db.updateTabKey(tab.id!, tab.tabKey?.toString() ?? '');
  }

  Future<void> updateTab(Tabsms tabsms) async {
    await db.updateEmp(tabsms);
    await getDataFromDb();
    update();
  }

  Future<List<Map<String, Object?>>> getctID() async {
    await getDataFromDb();
    final result = await db.getEmpList();
    update();
    return result;
  }

  Future<void> gETTABSlength() async {
    await getDataFromDb();
    update();
  }

  Future<void> deleteCACHE() async {
    await db.deleteTabsWithUrlEndingWithNumbers();
    await getDataFromDb();
    shieldSettings.maxLength.value = pestabs.length;
    update();
  }

  Future<void> deleteAllTabs() async {
    await db.deleteAll();
    pestabs.clear();
    count.value = 0;
    shieldSettings.maxLength.value = 0;
    shieldSettings.cl.value = 0;
    update();
  }

  Future<int> gETTABSlengthX() async {
    return pestabs.length;
  }
}
