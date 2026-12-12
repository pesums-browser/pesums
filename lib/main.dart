// // ignore_for_file: unnecessary_null_comparison, unnecessary_string_interpolations, prefer_const_constructors_in_immutables, unnecessary_type_check, prefer_typing_uninitialized_variables, avoid_print, prefer_final_fields, prefer_iterable_wheretype, prefer_const_constructors, deprecated_member_use, prefer_const_literals_to_create_immutables, library_private_types_in_public_api, use_build_context_synchronously, unused_element, curly_braces_in_flow_control_structures, unused_import
// _BoLFVuWD4iXiEzdRKwWmowSSx0oLi34Canl5Rjp94M
// ignore_for_file: use_build_context_synchronously, deprecated_member_use, avoid_print, curly_braces_in_flow_control_structures

// https://2captcha.com/demo/cloudflare-turnstile

// https://www.cloudflare.com/products/turnstile/

//106349292
// bluetoothctl connect 87:77:1F:27:09:AC
// bluetoothctl scan on
// git add -A
// git status
// git commit -m "2.1.1 a good version"
// rafaybaloch.com


// The webpage at https://www.youtube.com/live_chat?continuation=0ofMyAOEARpeQ2lrcUp3b1lWVU15ZDB0bWFteHBiMDlEVEZBMGVGRk5UMWRPWTJkbkVndFdhMkprZGpFd1pVWmpTUm9UNnFqZHVRRU5DZ3RXYTJKa2RqRXdaVVpqU1NBQk1BQSUzRDABggEMCAQYAiAAKAAwADgAiAEBoAGpzqHsp5uYA6gBALIBAA%253D%253D&dark_theme=true&authuser=0 might be temporarily down or it may have moved permanently to a new web address.




import 'dart:async';
import 'dart:io' as io;
import 'dart:io';
import 'dart:math';
import 'dart:collection';
import 'dart:ui' as ui;
import 'package:app_links/app_links.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:pesums/Tabs/allTabs.dart';
import 'package:pesums/Tabs/support.dart';
import 'package:pesums/achilles/achilles.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:media_store_plus/media_store_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pesums/Private_Tabs/privatedatabaseoTabs.dart';
import 'package:pesums/book_marks/code/db_book_marks.dart';
import 'package:pesums/downloadfile/downloadingdatabase.dart';
import 'package:pesums/getX/agxc.dart';
import 'package:pesums/main_browser_pesums/logics/searchengines.dart';
import 'package:pesums/main_browser_pesums/logics/visits_record.dart';
import 'package:pesums/main_browser_pesums/main_pb_class/pesumsbrowser.dart';
import 'package:pesums/main_browser_pesums/shield/useragents.dart';
import 'package:pesums/main_browser_pesums/widgets/allfunWidgets.dart';
import 'package:pesums/password_manager/pm_db_sc.dart';
import 'package:pesums/perfectDownloader/iface.dart';
import 'package:pesums/perfectDownloader/perfectdownloader.dart';
import 'package:pesums/recent_searching_shortcut/databaserecentsearch.dart';
import 'package:pesums/settings/settingpagecontroling.dart';
import 'package:pesums/settings/settings_db/settings_db.dart';
import 'package:pesums/settings/settings_functions/e_mail_fb.dart';
import 'package:pesums/settings/settings_functions/sitesettings.dart';
import 'package:pesums/sqfLite_History/historyDatabase.dart';
import 'package:pesums/sqfLite_History/historyView.dart';
import 'Tabs/databaseoTabs.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'AppLangChangFung/applangchangfund.dart';
import 'main_browser_pesums/logics/logicscodesdb.dart';

WebViewEnvironment? webViewEnvironment;

// Call this once in your app startup, before anything loads
// Put it in main() or your root widget's initState()
Future<void> clearFilePickerCache() async {
  try {
    final cacheDir = await getTemporaryDirectory();
    final filePickerDir = Directory('${cacheDir.path}/file_picker');
    if (await filePickerDir.exists()) {
      await filePickerDir.delete(recursive: true);
      debugPrint('file_picker cache cleared: ${filePickerDir.path}');
    }
  } catch (e) {
    debugPrint('file_picker cache clear failed: $e');
  }
}











Future<void> main() async {
  // 1. ALWAYS first — nothing works without this
  WidgetsFlutterBinding.ensureInitialized();
SupportService.instance.init();
  // 2. Platform-level init
  await _configureSystemUI();
  await _configurePlatform();
  await initUserAgents();
  await clearFilePickerCache();

  // 3. Flutter downloader + MediaStore before any DM usage
  try {
    await MediaStore.ensureInitialized().timeout(const Duration(seconds: 5));
  } catch (_) {
   debugPrint('!! MediaStore init failed');
  }

  // 4. DB init before controllers that need them
  await TabsDatabase().initializeDatabase();
  await VisitDB.init();

  // 5. GetX registrations — dependencies before dependents
  Get.put(NavController());
  Get.put(PerfectDownloader(), permanent: true);
  Get.put(TabsmsController());

  final dm = Get.put(DownloadManager(), permanent: true);
  try {
    await dm.ready;
  } catch (e) {
   debugPrint('[DM] ready failed: $e');
  }
 debugPrint('[DM] main instance hashCode: ${dm.hashCode}');

  runApp(const Oxeiyueh());
}

Future<void> _configureSystemUI() async {
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
      statusBarIconBrightness: Brightness.dark,
      statusBarColor: Colors.white,
    ),
  );
  await SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
  );
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
}

Future<void> _configurePlatform() async {
  if (kIsWeb) return;
  if (defaultTargetPlatform == TargetPlatform.windows) {
    final availableVersion = await WebViewEnvironment.getAvailableVersion();
    if (availableVersion == null) {
      throw Exception('Failed to find an installed WebView2 Runtime.');
    }

    final supportDir = await getApplicationSupportDirectory();
    webViewEnvironment = await WebViewEnvironment.create(
      settings: WebViewEnvironmentSettings(
        userDataFolder: '${supportDir.path}/webview',
      ),
    );
  } else if (defaultTargetPlatform == TargetPlatform.android) {
    await InAppWebViewController.setWebContentsDebuggingEnabled(kDebugMode);
  }
}

// ── Safe step runner ───────────────────────────────────────────────────────────
const Duration _kStepTimeout = Duration(seconds: 8);

final Map<String, String> _bootFailures = {};

Future<void> _step(String name, Future<void> Function() fn) async {
 debugPrint('>> $name starting');
  try {
    await fn().timeout(_kStepTimeout, onTimeout: () {
      throw TimeoutException('$name exceeded ${_kStepTimeout.inSeconds}s');
    });
   debugPrint('>> $name OK');
  } on TimeoutException catch (e) {
    _bootFailures[name] = 'TIMEOUT: $e';
   debugPrint('!! $name TIMED OUT — skipping');
  } catch (e, st) {
    _bootFailures[name] = 'ERROR: $e';
   debugPrint('!! $name FAILED: $e\n$st');
  }
}

Future<void> setupDependencies() async {
  await _step('LanguageManager', () async {
    Get.put(LanguageManager());
    await Get.find<LanguageManager>().loadLanguage();
  });

  // PAS has no known dependency on anything else — safe to construct early.
  // PesumsBrowserDailogs.onInit() needs this to already exist.
  await _step('PAS', () async {
    Get.put(PAS());
  });

  // Achilles constructor/onInit does NOT need ShieldSettings (only .init() does,
  // per the "Achilles.init (achilles.dart:289:26)" crash) — safe to construct now.
  await _step('Achilles:construct', () async {
    Get.put(Achilles());
  });

  // ShieldSettings.onInit() needs Achilles — now satisfied.
  await _step('Controllers', () async {
    final shieldSettings = Get.put(ShieldSettings());
    shieldSettings.textEditingController = TextEditingController();
    shieldSettings.passwordController = TextEditingController();
    shieldSettings.emailController = TextEditingController();
    Get.put(SitesSettings());
  });

  // Achilles.init() needs ShieldSettings — now satisfied.
  await _step('Achilles:init', () async {
    await Get.find<Achilles>().init();
  });
  Get.put(DeepLinkController());
  await _step('DB:Tabs', () async {
    final db = TabsDatabase();
    await db.initializeDatabase();
    Get.put(db);
  });

  await _step('DB:PrivateTabs', () async {
    final db = PrivateTabsDatabase();
    await db.initializeDatabase();
    Get.put(db);
  });

  await _step('DB:History', () async {
    final db = Historydatabase();
    await db.initializeDatabase();
    Get.put(db);
  });

  await _step('DB:Bookmarks', () async {
    final db = BookmarkDB();
    await db.initializeDatabase();
    Get.put(db);
  });

  await _step('DB:Passwords', () async {
    final db = CredentialDb();
    await db.init();
    Get.put(db);
  });

  await _step('DB:RecentSearch', () async {
    final db = RecentSearchingShortcutsdatabase();
    await db.initializeDatabase();
    Get.put(db);
  });

  await _step('DB:Downloads', () async {
    final db = DownloadingDatabase();
    await db.initializeDatabase();
    Get.put(db);
  });

  await _step('DB:CustomSearch', () async {
    final db = CustomSearchEngineasDefault();
    await db.initializeDatabase();
    Get.put(db);
  });

  // PesumsBrowserDailogs.onInit() needs PAS — satisfied at the very first step.
  await _step('PesumsBrowserDailogs', () async {
    Get.put(PesumsBrowserDailogs());
    await Get.find<PesumsBrowserDailogs>().init();
  });

  if (_bootFailures.isEmpty) {
   debugPrint('>> setupDependencies: all OK');
  } else {
   debugPrint('>> setupDependencies done with ${_bootFailures.length} failure(s):');
    _bootFailures.forEach((k, v) =>debugPrint('   [$k] $v'));
  }
}

// ── Root app ──────────────────────────────────────────────────────────────────
class Oxeiyueh extends StatelessWidget {
  const Oxeiyueh({super.key});












  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      debugShowMaterialGrid: false,
      darkTheme: ThemeData.light(),
      themeMode: ThemeMode.light,
      title: 'Pesums',
      color: Colors.white,
      theme: _buildThemeData(),
      home: const _BootstrapScreen(),
    );
  }

  ThemeData _buildThemeData() {
    return ThemeData.light().copyWith(
      textTheme: const TextTheme(
        bodyMedium: TextStyle(
          fontSize: 13,
          fontFamily: 'OCRF',
          color: Colors.black,
          fontWeight: FontWeight.bold,
        ),
      ),
      shadowColor: Colors.white,
      popupMenuTheme: PopupMenuThemeData(
        elevation: 44,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
      ),
      canvasColor: const Color.fromARGB(255, 255, 255, 255),
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: Color(0xFFA6C6FF),
        onPrimary: Color.fromRGBO(125, 186, 255, 1),
        secondary: Color(0xFFFFFFFF),
        primaryContainer: Color(0xFFFF6D34),
        onSecondary: Color(0xFFFFFFFF),
        error: Colors.grey,
        onError: Colors.white,
        background: Color(0xFFFFFFFF),
        onBackground: Colors.white,
        surface: Color.fromRGBO(255, 255, 255, 1),
        onSurface: Color(0xFC565656),
      ),
      buttonTheme: const ButtonThemeData(
        minWidth: 0,
        padding: EdgeInsets.zero,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) return Colors.blue;
          return Colors.grey;
        }),
        checkColor: MaterialStateProperty.all(Colors.white),
        overlayColor: MaterialStateProperty.all(Colors.transparent),
      ),
      scrollbarTheme: const ScrollbarThemeData(
        thickness: MaterialStatePropertyAll(22),
        thumbColor: MaterialStatePropertyAll(
          ui.Color.fromARGB(255, 235, 235, 235),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color.fromARGB(255, 255, 255, 255),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        selectionHandleColor: ui.Color.fromARGB(252, 160, 240, 0),
        cursorColor: ui.Color.fromARGB(255, 28, 28, 28),
        selectionColor: ui.Color.fromARGB(120, 113, 196, 255),
      ),
      hintColor: const Color(0xFF585858),
      splashColor: Colors.transparent,
      hoverColor: Colors.transparent,
      primaryColor: const Color.fromARGB(255, 255, 120, 17),
      highlightColor: Colors.transparent,
    );
  }
}

// ── Bootstrap screen ──────────────────────────────────────────────────────────
class _BootstrapScreen extends StatefulWidget {
  const _BootstrapScreen();

  @override
  State<_BootstrapScreen> createState() => _BootstrapScreenState();
}

class _BootstrapScreenState extends State<_BootstrapScreen> {
  String? _currentStep;
  String? _error;
  bool _depsReady = false;

  static const _bootLines = [
    "raising the shield…",
    "hiding your fingerprint…",
    "muting webrtc leaks…",
    "scrambling your canvas…",
    "quieting webgl…",
    "arming ad defenses…",
    "reading blocklists…",
    "finishing up settings…",
    "tightening the shield…",
    "running final checks…",
    "almost ready…",
  ];

  int _bootLineIndex = 0;
  Timer? _bootLineTimer;

  @override
  void initState() {
    super.initState();
    _boot();
    _bootLineTimer = Timer.periodic(const Duration(milliseconds: 101), (_) {
      if (!mounted) return;
      setState(() {
        if (_bootLineIndex < _bootLines.length - 1) {
          _bootLineIndex++;
        } else {
          _bootLineTimer?.cancel();
        }
      });
    });


  }

  @override
  void dispose() {
    _bootLineTimer?.cancel();
    super.dispose();
  }

  Future<void> _boot() async {
    try {
      await setupDependencies();
      // final license = Get.find<LicenseController>();
      // await license
      //     .initialCheckDone; // wait for the SAME check, don't start a new one
     
      if (mounted) setState(() => _depsReady = true);
    } catch (e) {
     debugPrint('!! BOOT FAILED: $e');
      if (mounted) setState(() => _error = e.toString());
    }
  }



  Widget _loadingScreen() {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(_bootLineIndex + 1, (i) {
              final isCurrent = i == _bootLineIndex;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 101),
                      transitionBuilder: (child, anim) =>
                          ScaleTransition(scale: anim, child: child),
                      child: isCurrent
                          ? const SizedBox(
                              key: ValueKey('pending'),
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 1.5,
                                color: ui.Color.fromARGB(255, 255, 78, 29),
                              ),
                            )
                          : const Icon(
                              Icons.check_circle,
                              key: ValueKey('done'),
                              size: 16,
                              color: ui.Color.fromARGB(255, 255, 78, 29),
                            ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _bootLines[i],
                      style: const TextStyle(
                          fontSize: 12,
                          letterSpacing: -1,
                          wordSpacing: 4,
                          color: ui.Color.fromARGB(255, 52, 52, 52),
                          fontFamily: 'BBQ'),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
      statusBarIconBrightness: Brightness.dark,
      statusBarColor: Colors.white,
    ));

    if (_error != null) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Boot failed:\n\n$_error',
              style: const TextStyle(
                  color: Colors.red, fontSize: 13, fontFamily: 'monospace'),
            ),
          ),
        ),
      );
    }

    // Still running setupDependencies()/licenseChecking() — show boot lines.
    if (!_depsReady) {
      return _loadingScreen();
    }

    // Deps are ready — now gate on the license state itself, still on this
    // same bootstrap screen, before _AppShell ever mounts.
    // final license = Get.find<LicenseController>();
    return _AppShell();
    // Obx(() {
    //   // final state = license.accessState.value;

    //   // if (state == AccessState.checking) {
    //   //   return _loadingScreen();
    //   // }

    //   // if (state == AccessState.needsDecision) {
    //   //   return const ChooseAccessScreen();
    //   // }

    //   // if (state == AccessState.expiredOpen &&
    //   //     !license.expiredAccessAcknowledged.value) {
    //   //   return const ChooseAccessScreen();
    //   // }

    //   // allowed, or expiredOpen+acknowledged
    //   return const _AppShell();
    // });
  }
}

// ── App shell ─────────────────────────────────────────────────────────────────
class _AppShell extends StatefulWidget {
  const _AppShell();

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> with WidgetsBindingObserver {
  late final PrivateTabsDatabase privatetabsdb;
  late final LanguageManager languageManager;
  late final PAS pas;
  late final ShieldSettings shieldSettings;
  late final Achilles achilles;
  final tabsGETXC = Get.find<TabsmsController>();

  bool apkisinbg = false;

  late final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;







  @override
  void initState() {
    super.initState();
    achilles = Get.find<Achilles>();
    // Get.find() here — setupDependencies() is fully complete before
    // _AppShell ever builds, so these are guaranteed to exist
    privatetabsdb = Get.find<PrivateTabsDatabase>();
    languageManager = Get.find<LanguageManager>();
    pas = Get.find<PAS>();
    shieldSettings = Get.find<ShieldSettings>();

    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    WidgetsBinding.instance.addObserver(this);
    initNotifications();
    WidgetsBinding.instance.addPostFrameCallback((_) async {

      final deepLink = Get.find<DeepLinkController>();

      // Give a real launch-via-link/shortcut a brief window to register itself
      // before we assume "no link" and open the default blank tab.
      await Future.delayed(const Duration(milliseconds: 100));

      if (!deepLink.linkHandledOnStartup) {
       debugPrint('[deeplink] dont open the tab now');
        await tabsGETXC.addTab();
      }
      // else: DeepLinkController already opened the one tab we need — do nothing.
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed)
      _handleResumed();
    else if (state == AppLifecycleState.paused)
      _handlePaused();
    else if (state == AppLifecycleState.detached) _handleDetached();
  }

  Future<bool> _hasPrivateTabs() async => await privatetabsdb.countEmp() > 0;

  Future<void> _handleResumed() async {
    if (await _hasPrivateTabs()) await showNotification();
    if (mounted)
      setState(() {
        apkisinbg = false;
      });
  }

  Future<void> _handlePaused() async {
    if (await _hasPrivateTabs()) await showNotification();
    if (mounted)
      setState(() {
        apkisinbg = true;
      });
  }

  Future<void> _handleDetached() async {
    if (await _hasPrivateTabs()) await showNotification();
  }

  Future<void> initNotifications() async {
    const androidSettings =
        AndroidInitializationSettings('ic_launcher_foreground');
    const initSettings = InitializationSettings(android: androidSettings);
    await flutterLocalNotificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: onSelectNotification,
    );
  }

  Future<void> onSelectNotification(NotificationResponse _) async {
    await closePRIVATEtabs();
  }

  Future<void> showNotification() async {
    const details = AndroidNotificationDetails(
      'private_tabs_channel',
      'Close Private tabs',
      importance: Importance.low,
      priority: Priority.low,
      ongoing: true,
      timeoutAfter: 9000,
      autoCancel: true,
    );
    await flutterLocalNotificationsPlugin.show(
      0,
      'Private tabs',
      'Close all Private tabs',
      const NotificationDetails(android: details),
    );
  }

  Future<void> closePRIVATEtabs() async {
    await privatetabsdb.deleteAll();
    if (io.Platform.isAndroid) {
      if (apkisinbg) SystemNavigator.pop();
    } else {
      io.exit(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      appBar: AppBar(
        toolbarHeight: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Color(0xFFFFFFFF),
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
      ),
      body:

          // DemoApp()

          RootPage(
              // url: '',
              // id: null,
              ),
    );
  }
}

// NAV CONTROLLER — single source of truth
class NavController extends GetxController {
  final page = 0.obs;
  void goTo(int index) {
    page.value = index;
    if (index == 1) {
      // tabsGETXC.loadFromDb();
    }
  }
}

// ROOT
class RootPage extends StatelessWidget {
  const RootPage({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavController>();
    return Obx(() => IndexedStack(
          index: nav.page.value,
          children: const [
            PageHome(),
            Jepage(),
          ],
        ));
  }
}

class Jepage extends StatefulWidget {
  const Jepage({super.key});
  @override
  State<Jepage> createState() => _JepageState();
}

class _JepageState extends State<Jepage> {
  @override
  Widget build(BuildContext context) {
    return SetPagCont();
  }
}

//
class PageHome extends StatefulWidget {
  const PageHome({super.key});
  @override
  State<PageHome> createState() => _PageHomeState();
}

class _PageHomeState extends State<PageHome> {
  final tabsGETXC = Get.find<TabsmsController>();
  final shieldSettings = Get.find<ShieldSettings>();

  @override
  Widget build(BuildContext context) {
    return _buildBrowserStack();
  }

  final Set<int> _visitedTabIds = {};
  int? _liveTabId;

  Widget _buildBrowserStack() {
    return Obx(() {
      final tabs = tabsGETXC.pestabs;
      if (tabs.isEmpty) {
        return const Center(
            child: CircularProgressIndicator(color: Colors.white));
      }

      return ValueListenableBuilder<int>(
        valueListenable: shieldSettings.cl,
        builder: (context, selectedId, _) {
          _liveTabId = selectedId;

          return IndexedStack(
            index: tabs
                .indexWhere((t) => t.id == selectedId)
                .clamp(0, tabs.length - 1),
            children: [
              for (final tab in tabs)
                tab.id == _liveTabId
                    ? PesumsBrowser(
                        key: ValueKey('tab_${tab.id}'),
                        url: tab.tabsUrl ?? '',
                        id: tab.id,
                        permanentTabKey: tab.id.toString(),
                      )
                    : KeyedSubtree(
                        key: ValueKey('placeholder_${tab.id}'),
                        child: const SizedBox.shrink(),
                      ),
            ],
          );
        },
      );
    });
  }
}

// PAGE 1 — Tabs
class PageTabs extends StatefulWidget {
  const PageTabs({super.key});
  @override
  State<PageTabs> createState() => _PageTabsState();
}

class _PageTabsState extends State<PageTabs> {
  final tabsGETXC = Get.find<TabsmsController>();

  @override
  void initState() {
    super.initState();

    tabsGETXC.loadFromDb();
  }

  @override
  Widget build(BuildContext context) {
    return Tabs(
      url: '',
    );
  }
}

class PageSettings extends StatefulWidget {
  const PageSettings({super.key});
  @override
  State<PageSettings> createState() => _PageSettingsState();
}

class _PageSettingsState extends State<PageSettings> {
  @override
  Widget build(BuildContext context) {
    return SetPagCont();
  }
}

// PAGE 3 — History
class PageHistory extends StatefulWidget {
  const PageHistory({super.key});
  @override
  State<PageHistory> createState() => _PageHistoryState();
}

class _PageHistoryState extends State<PageHistory> {
  @override
  Widget build(BuildContext context) {
    return History();
  }
}

class DeepLinkController extends GetxController {
  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _sub;
  final tabsGETXC = Get.find<TabsmsController>();

  bool linkHandledOnStartup = false;

  String? _lastUrl;
  DateTime? _lastAt;
  static const _dedupeWindow = Duration(seconds: 3);

  static const _shortcutChannel = MethodChannel('shortcut_channel');

  @override
  void onInit() {
    super.onInit();
    _init();
  }

  Future<void> _init() async {
    // Register the live handler FIRST so nothing sent during the awaits below is lost.
    _shortcutChannel.setMethodCallHandler((call) async {
      if (call.method == 'onShortcutTapped') {
        final url = call.arguments as String?;
        if (url != null && url.contains('.')) {
          await _handleIncomingLink(Uri.parse(url), source: 'shortcut_channel');
        }
      }
    });

    // Cold start via native channel (covers http/https VIEW + shortcuts).
    try {
      final coldUrl =
          await _shortcutChannel.invokeMethod<String>('getShortcutUrl');
      if (coldUrl != null && coldUrl.contains('.')) {
        await _handleIncomingLink(Uri.parse(coldUrl), source: 'cold_start');
      }
    } catch (e) {
     debugPrint('[DeepLink] getShortcutUrl error: $e');
    }

    // Live stream. Deduped, so a duplicate emission can't open a second tab.
    await _sub?.cancel();
    _sub = _appLinks.uriLinkStream.listen(
      (uri) => _handleIncomingLink(uri, source: 'stream'),
      onError: (e) =>debugPrint('uriLinkStream error: $e'),
    );
  }

  Future<void> _handleIncomingLink(Uri uri, {required String source}) async {
    final url = uri.toString();
    if (!url.contains('.')) return;

    // Synchronous check-and-set BEFORE any await, so concurrent deliveries can't both pass.
    final now = DateTime.now();
    if (_lastUrl == url &&
        _lastAt != null &&
        now.difference(_lastAt!) < _dedupeWindow) {
     debugPrint('[DeepLink] ignored duplicate from $source: $url');
      return;
    }
    _lastUrl = url;
    _lastAt = now;

   debugPrint('[DeepLink] incoming from $source: $url');
    linkHandledOnStartup = true;

    try {
      final newId = await tabsGETXC.openTabFromShortcut(url);
      final ctrl = await _waitForController(newId);
      if (ctrl != null) {
        await shieldSettings.loadUrl(url, ctrl);
      } else {
       debugPrint('[DeepLink] controller never appeared for tab $newId: $url');
      }
    } finally {
      // Measure the window from completion, not from start.
      _lastAt = DateTime.now();
    }
  }

  Future<InAppWebViewController?> _waitForController(int tabId,
      {int retries = 100}) async {
    for (int i = 0; i < retries; i++) {
      final ctrl = shieldSettings.getController(tabId);
      if (ctrl != null) return ctrl;
      await Future.delayed(const Duration(milliseconds: 100));
    }
    return null;
  }

  @override
  void onClose() {
    _sub?.cancel();
    _shortcutChannel.setMethodCallHandler(null);
    super.onClose();
  }
}







