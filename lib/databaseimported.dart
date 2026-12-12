import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:pesums/Private_Tabs/privatedatabaseoTabs.dart';
import 'package:pesums/Tabs/databaseoTabs.dart';
import 'package:pesums/achilles/achilles.dart';
import 'package:pesums/book_marks/code/db_book_marks.dart';
import 'package:pesums/sqfLite_History/historyDatabase.dart';
import 'package:pesums/book_marks/code/model_book_marks.dart';
import 'package:pesums/getX/agxc.dart';
import 'package:pesums/main_browser_pesums/logics/logicscodesdb.dart';
import 'package:pesums/main_browser_pesums/logics/searchengines.dart';
import 'package:pesums/main_browser_pesums/widgets/allfunWidgets.dart';
import 'package:pesums/password_manager/pm_db_sc.dart';
import 'package:pesums/password_manager/password_manager.dart';
import 'package:pesums/perfectDownloader/perfectdownloader.dart';
import 'package:pesums/recent_searching_shortcut/databaserecentsearch.dart';
import 'package:pesums/settings/settings_db/settings_db.dart';
import 'package:pesums/settings/settings_functions/sitesettings.dart';
import 'package:pesums/sqfLite_History/historyDatabase.dart';


class DatabaseManager {
  static final DatabaseManager _instance = DatabaseManager._internal();

  late final Future<void> _initFuture;

  late final PerfectDownloader filedb;
  late final DownloadManager dlm;

  // late final PNS pns;
  late final PAS pas;
  late final Historydatabase myDatabase;
  late final TabsDatabase myDatabaseTabsms;
  late final BookmarkDB bookmarkDB;
  late final CredentialDb passgerdb;
  late final PrivateTabsDatabase privatetabsdb;
  late final SitesSettings sitesettingsX;
  late final ShieldSettings shieldSettings;
  late final RecentSearchingShortcutsdatabase srxdb;
  late final PesumsBrowserDailogs pesumsBrowserDailogs;
  late final Achilles achilles;
  late final CustomSearchEngineasDefault cseuad;

  factory DatabaseManager() => _instance;

  DatabaseManager._internal() {
    _initFuture = _initializeDatabases();
  }

  Future<void> _initializeDatabases() async {
    try {
      // Non-async dependencies
      filedb = PerfectDownloader();
      // pns = PNS();      
     dlm = Get.find<DownloadManager>();

      pas = PAS();
Get.put(pas); // register it so Get.find() works everywhere
      achilles = Achilles();
      sitesettingsX = SitesSettings();
      shieldSettings = ShieldSettings();
      
      pesumsBrowserDailogs = PesumsBrowserDailogs();

      // Async-initialized databases
      cseuad = CustomSearchEngineasDefault();
      await cseuad.initializeDatabase();
      
      
      myDatabase = Historydatabase();
      await myDatabase.initializeDatabase();

      myDatabaseTabsms = TabsDatabase();
      await myDatabaseTabsms.initializeDatabase();

      bookmarkDB = BookmarkDB();
      await bookmarkDB.initializeDatabase();

      passgerdb = CredentialDb();
      await passgerdb.init();

      privatetabsdb = PrivateTabsDatabase();
      await privatetabsdb.initializeDatabase();

      srxdb = RecentSearchingShortcutsdatabase();
      await srxdb.initializeDatabase();
    } catch (e, st) {
      print('❌ Error initializing databases: $e\n$st');
    }
  }

  Future<void> get init => _initFuture;
}
