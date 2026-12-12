// ignore_for_file: non_constant_identifier_names, unused_field, deprecated_member_use, unrelated_type_equality_checks, unnecessary_brace_in_string_interps, unnecessary_string_escapes, prefer_interpolation_to_compose_strings, prefer_typing_uninitialized_variables, avoid_print, curly_braces_in_flow_control_structures, collection_methods_unrelated_type, use_build_context_synchronously, strict_top_level_inference
// most required and needed file and that code so important more then backbone like its mind of software
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:media_store_plus/media_store_plus.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pesums/AppLangChangFung/applangchangfund.dart';
import 'package:pesums/Private_Tabs/privatedatabaseoTabs.dart';
import 'package:pesums/Tabs/modeloTabs.dart' hide Tabsms;
import 'package:pesums/Private_Tabs/privatemodeloTabs.dart';
import 'package:pesums/Tabs/databaseoTabs.dart';
import 'package:pesums/Tabs/modeloTabs.dart' hide Tabsms;
import 'package:http/http.dart' as http;
import 'package:pesums/achilles/achilles.dart';

import 'package:pesums/book_marks/code/db_book_marks.dart';
import 'package:pesums/book_marks/code/model_book_marks.dart';
import 'package:pesums/downloadfile/downloadingdatabase.dart';
import 'package:pesums/downloadfile/downloadingmodel.dart';
import 'package:pesums/main_browser_pesums/logics/visits_record.dart';
import 'package:pesums/main_browser_pesums/main_pb_class/pesumsbrowser.dart';
import 'package:pesums/recent_searching_shortcut/databaserecentsearch.dart';
import 'package:pesums/recent_searching_shortcut/modelofrecentsearch.dart';
import 'package:pesums/sqfLite_History/historyDatabase.dart';
import 'package:pesums/sqfLite_History/historyModel.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ShieldSettings extends GetxController {
  final Map<int, InAppWebViewController> _controllers = {};

  InAppWebViewController? webViewController;

// Replace the single Rx<String> currentUrl with a map keyed by tab id.
  final RxMap<String, String> tabCurrentUrls = <String, String>{}.obs;

  String getCurrentUrl(String tabId) {
    return tabCurrentUrls[tabId] ?? '';
  }

  void setCurrentUrl(String tabId, String url) {
    tabCurrentUrls[tabId] = url;
  }

  final Map<int, TextEditingController> _textControllers = {};
  final Map<int, FocusNode> _focusNodes = {};

  TextEditingController getTextController(int tabId) {
    return _textControllers[tabId] ??= TextEditingController();
  }

  FocusNode getFocusNode(int tabId) {
    return _focusNodes[tabId] ??= FocusNode();
  }

  void removeTextController(int tabId) {
    _textControllers[tabId]?.dispose();
    _textControllers.remove(tabId);
    _focusNodes[tabId]?.dispose();
    _focusNodes.remove(tabId);
  }

  final tabsGETXC = Get.find<TabsmsController>();

  final RxBool findinpage = false.obs;

  Achilles? _achilles;

  Achilles get achilles => _achilles ??= Get.find<Achilles>();
  bool initialLinkConsumed = false;

  @override
  void onInit() {
    super.onInit();

    _startDisplayTimer();
  }

  String activeLoadingHost =
      ''; // last confirmed host allowed to fire callbacks
  LanguageManager get languageManager => Get.find<LanguageManager>();
  late DownloadingDatabase filedb = Get.find();
  late BookmarkDB bookmarkDB = Get.find();
  List<Tabsms> pestabs = List.empty(growable: true);

  late RecentSearchingShortcutsdatabase srxdb = Get.find();

  final runrn = ValueNotifier<int>(Random().nextInt(1001001));
  void grunran() {
    // No more identity change. "Rebuilding" a webview's shield state
    // must NOT change which tab.id owns the controller — that key must
    // stay stable for the tab's entire lifetime.
    removeController(runrn.value);
    achilles.keepAliveMap.remove(runrn.value.toString());
    achilles.loadedKeys.remove(runrn.value);
   debugPrint(
        '🔑 grunran: cleared controller/keepAlive for tab ${runrn.value}, awaiting re-registration');
  }

  late TextEditingController textEditingController;

// ADD:
// final Map<String, TextEditingController> textEditingController = {};
// TextEditingController getTextController(String tabKey) {
//   return textEditingController.putIfAbsent(tabKey, () => TextEditingController());
// }

  final TextEditingController idController = TextEditingController();
  final TextEditingController siih = TextEditingController();
  final TextEditingController sinih = TextEditingController();
  final TextEditingController urlController = TextEditingController();

  late TextEditingController passwordController;
  late TextEditingController emailController;
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  void icRp() {
    while (Navigator.canPop(context as BuildContext)) {
      Navigator.of(context as BuildContext).pop();
    }
  }

  final FocusNode focusNode = FocusNode();
  late bool connectionsecured = true;

  String? urlfromtab = '';

  late bool isFico = false;

  late bool searchtime = true;
  String? url;
  late bool isLoading = true;

  bool loadpagenow = false;
  bool freshstart = false;
  late bool youtube = false;
  late bool chatgpt = true;
  late bool copilot = false;
  late bool facebook = false;
  late bool continueanyway = false;

  late Uint8List faviconBytesfico;
  late bool history = false;

  Uint8List? _faviconBytes;
  String? hOSTOPSITE = '';

  double progressDownload = 0.0;
  late bool isShow = false;
  late bool readmore = false;
  late bool readmoreaction = true;
  late bool shitwords = false;

  final String bravese = "https://search.brave.com/search?q=";
  final String duckduckgose = "https://duckduckgo.com/?q=";
  final String mojeekse = "https://www.mojeek.com/search?q=";
  // final String kagise = "https://kagi.com/search?q=";
  // final String presearchse = "https://presearch.com/search?q=";
  final String startpagese = "https://www.startpage.com/sp/search?query=";
  String customse = ""; // user sets this
  late bool isScrolled = true;
  late bool clEar = false;
  late bool pasteURL = true;
  late bool hasLoaded = false;
  late bool search = false;
  late bool wEbLOadiErrO = true;
  late bool google = false;
  late bool isFemale = false;
  late bool share = false;
  late bool optionsaboutsite = false;
  late bool connected = false;
  var userissearching = true;
  var huawei = 1;

  late bool isRunning = false;
  late bool acV = false;

  var stoploading = 1;
  late bool idmX = false;
  late bool aRtAb = true;

  late final bool hasInsertedAndUpdated = false;

  late bool blockads = true;
  late bool loadXenu = false;

  int mATU = 0;
  bool asf0 = true;
  late bool l_tu = false;
  late Map<String, Object> pesumssettingsdata = {};
  // late bool blockfingerprinting = true;
  // late bool viewBlockingTrackersandads = false;
  // late bool viewBlockCookies = false;
  // late bool forgetMeWhenICloseThisSite = false;
  // late bool blockScript = false;
  // late int cookiesSelectingValue = 3;
  // late int adsAnd_TrackersSelectingValue = 3;
  // late int searchengineSelectingValue = 1;
  // late bool dekstop = false;
  // late bool pesumsSHIELD = true;
  late bool you_TUBE = false;
  late bool co_PILOT = false;
  late bool face_BOOK = false;
  int elapsedTimeInSeconds = 0; // Track elapsed time in seconds
  int makebrk = 0; // Track elapsed time in seconds
  Timer? timer; // Timer object
  Timer? aboutBLANK;
  late bool aofs = false;
  late bool aboutblankcff = true;
  String userAgent = "";
  late bool isbme = false;

  TabsDatabase myDatabaseTabsms = TabsDatabase();
  Future<List<Tabsms>> getDataFromDboTabsms() async {
    await myDatabaseTabsms.initializeDatabase();
    List<Map<String, Object?>> map = await myDatabaseTabsms.getEmpList();
    return map.map((e) => Tabsms.fromMap(e)).toList();
  }

  var _data;
  Future<void> _fetchData() async {
    final data = await getDataFromDboTabsms();
    _data = data;
  }

  final cl = ValueNotifier<int>(0);

  final maxLength = ValueNotifier<int>(0);

  Future<int> getMaxLength() async {
    final count = await myDatabaseTabsms.countRows();
    return maxLength.value = count;
  }

  Future<int> getId() async {
    final int realId = await myDatabaseTabsms.getMaxId();
    return cl.value = realId;
  }

// In ShieldSettings — two separate concerns
  String? filePath; // for initialUrlRequest (cleared after use)
  String? _lastTempPath; // for delete tracking (persists until next pick)

  Future<void> pickAndLoadFile(controller) async {
    final String? previousTemp = _lastTempPath;

    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: [
        "html",
        "htm",
        "js",
        "css",
        "txt",
        "md",
        "jpg",
        "jpeg",
        "png",
        "gif",
        "svg",
        "ico",
        "json",
        "xml",
        "webm",
        "mp4",
        "mp3",
        "ogg"
      ],
    );

    if (result == null) return;

    final String? newPath = result.files.single.path;
    final String? identifier = result.files.single.identifier;

    if (newPath != null && await File(newPath).exists()) {
      final String ext = newPath.split('.').last.toLowerCase();
      if ({'mkv', 'avi', 'mov', 'flv', 'wmv', 'ts', 'rmvb', 'divx'}
          .contains(ext)) {
        // Delete immediately from cache — don't let it sit
        try {
          await File(newPath).delete();
          debugPrint('Unsupported file deleted from cache: $newPath');
        } catch (e) {
          debugPrint('Unsupported file delete failed: $e');
        }
        Fluttertoast.showToast(msg: 'Can\'t Open This File');
        return;
      }

      _lastTempPath = newPath;
      filePath = newPath;

      controller.loadUrl(
        urlRequest: URLRequest(url: WebUri("file://$newPath")),
      );

      filePath = null;
    } else if (identifier != null) {
      _lastTempPath = null;
      filePath = null;

      controller.loadUrl(
        urlRequest: URLRequest(url: WebUri(identifier)),
      );
    } else {
      debugPrint("Could not open file: no valid path or identifier");
      return;
    }

    if (previousTemp != null) {
      try {
        final old = File(previousTemp);
        if (await old.exists()) {
          await old.delete();
          debugPrint('Old temp deleted: $previousTemp');
        }
      } catch (e) {
        debugPrint('Temp delete failed: $e');
      }
    }
  }

  Future<String?> getContentUri(Uri fileUri) async {
    if (Platform.isAndroid) {
      return "${fileUri.path}";
    }
    return fileUri.toString();
  }

  Future<void> handleAndroidIntent(String intentUrl) async {
    try {
      final parsed = Uri.parse(intentUrl);
      final package = parsed.queryParameters['id'];
      final fallback = parsed.queryParameters['url'];

      // Try direct package launch first
      if (package != null) {
        final playStoreUrl =
            'https://play.google.com/store/apps/details?id=$package';
        if (await canLaunch(playStoreUrl)) {
          await launch(playStoreUrl);
          return;
        }
      }

      // Fallback to URL
      if (fallback != null && await canLaunch(fallback)) {
        await launch(fallback);
        return;
      }

      // Final fallback to raw intent
      if (await canLaunch(intentUrl)) {
        await launch(intentUrl);
        return;
      }

      throw 'Could not handle intent: $intentUrl';
    } catch (e) {
     debugPrint('Intent Handling Error: $e');
    }
  }

  late GlobalKey webViewKey = GlobalKey();

  void toggleKeys() {
    // setState(() {
    // Assign a new instance — this forces rebuild
    webViewKey = GlobalKey();
    // });
  }

  void setController(int tabKey, InAppWebViewController c) {
    if (tabKey == 0) {
     debugPrint('🎮🎮🎮 setController: rejected tabKey 0 — runrn not ready');
      return;
    }
    _controllers[tabKey] = c;
   debugPrint('🎮🎮🎮 Controller registered for tabKey $tabKey');
  }

  InAppWebViewController? getController(int tabKey) {
    return _controllers[tabKey];
  }

  void removeController(int tabKey) {
   debugPrint(
        '🗑️ removeController called for tabKey $tabKey (had entry: ${_controllers.containsKey(tabKey)})');
    _controllers.remove(tabKey);
  }

  void removeAllControllers() {
    _controllers.clear();
    // webViewController.pause();
  }

  void debugPrintAllControllers() async {
   debugPrint('🎮 ====== CONTROLLER MAP ======');
   debugPrint('🎮 Active tabKey: ${runrn.value}');

    // Snapshot first — setController() can run concurrently from another
    // tab's onWebViewCreated while we're awaiting getUrl()/getTitle() below,
    // which would otherwise mutate _controllers mid-iteration and crash.
    final snapshot = Map<int, InAppWebViewController>.from(_controllers);
   debugPrint('🎮 Total controllers: ${snapshot.length}');

    for (final entry in snapshot.entries) {
      final tabKey = entry.key;
      final ctrl = entry.value;

      try {
        final url = await ctrl.getUrl();
        final title = await ctrl.getTitle();
        if (runrn.value == tabKey &&
            url != null &&
            textEditingController.text.isEmpty &&
            url.toString().isNotEmpty) {
          textEditingController.text = url.toString();
          achilles.currentUrl.value = url.toString();
          userissearching = false;
        }
       debugPrint(
            '🎮 tabKey: $tabKey | url: $url | title: $title VALUES- ${cl.value}');
      } catch (e) {
       debugPrint('🎮 tabKey: $tabKey | ERROR getting url: $e');
      }
    }

   debugPrint('🎮 ============================');
  }

  String xuxrl = 'https://google.com';

  Future<void> delete1cookie1site({
    required WebUri url,
    required String name,
  }) async {
   debugPrint("🔧 Deleting cookie [$name] from [$url]...");
    await CookieManager.instance().deleteCookie(url: url, name: name);
   debugPrint("✅ Attempted delete.");
  }

  Future<void> dws() async {
    await WebStorageManager.instance().deleteAllData();
  }

  Future<void> makenewbornbrowser() async {
    // cookies
    await CookieManager.instance().deleteAllCookies();
    await CookieManager.instance().removeSessionCookies();

    // all web storage (localStorage, sessionStorage, IndexedDB, WebSQL)
    await WebStorageManager.instance().deleteAllData();

    // cache
    await InAppWebViewController.clearAllCache();

    // SSL/client cert
    await InAppWebViewController.clearClientCertPreferences();

    // android specific
    if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        final androidController = webViewController!.android;
        await androidController.clearSslPreferences();
        await androidController.clearHistory();
      } catch (_) {}
    }

    // iOS specific
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      try {
        final iosManager = WebStorageManager.instance().ios;
        final records = await iosManager.fetchDataRecords(
          dataTypes: {
            IOSWKWebsiteDataType.WKWebsiteDataTypeCookies,
            IOSWKWebsiteDataType.WKWebsiteDataTypeSessionStorage,
            IOSWKWebsiteDataType.WKWebsiteDataTypeLocalStorage,
            IOSWKWebsiteDataType.WKWebsiteDataTypeIndexedDBDatabases,
            IOSWKWebsiteDataType.WKWebsiteDataTypeWebSQLDatabases,
            IOSWKWebsiteDataType.WKWebsiteDataTypeDiskCache,
            IOSWKWebsiteDataType.WKWebsiteDataTypeMemoryCache,
            IOSWKWebsiteDataType.WKWebsiteDataTypeOfflineWebApplicationCache,
          },
        );
        await iosManager.removeDataFor(
          dataTypes: {
            IOSWKWebsiteDataType.WKWebsiteDataTypeCookies,
            IOSWKWebsiteDataType.WKWebsiteDataTypeSessionStorage,
            IOSWKWebsiteDataType.WKWebsiteDataTypeLocalStorage,
            IOSWKWebsiteDataType.WKWebsiteDataTypeIndexedDBDatabases,
            IOSWKWebsiteDataType.WKWebsiteDataTypeWebSQLDatabases,
            IOSWKWebsiteDataType.WKWebsiteDataTypeDiskCache,
            IOSWKWebsiteDataType.WKWebsiteDataTypeMemoryCache,
            IOSWKWebsiteDataType.WKWebsiteDataTypeOfflineWebApplicationCache,
          },
          dataRecords: records,
        );
      } catch (_) {}
    }

    webViewController!.reload();
  }

  // final List<ContentBlocker> contentBlockers = [];

  void youTUBE() async {
    aRtAb = true;
    if (you_TUBE) {
      textEditingController.text = 'https://youtube.com/';
      search = true;
      loadUrl(textEditingController.text.toString(), webViewController);
      await Future.delayed(Duration(seconds: 3));
      you_TUBE = false;
    }
  }

  void coPILOT() async {
    aRtAb = true;
    if (co_PILOT) {
      textEditingController.text = 'https://copilot.com/';
      search = true;
      loadUrl(textEditingController.text.toString(), webViewController);
      await Future.delayed(Duration(seconds: 3));
      co_PILOT = false;
    }
  }

  void faceBOOK() async {
    aRtAb = true;
    if (face_BOOK) {
      textEditingController.text = 'https://facebook.com/';
      search = true;
      loadUrl(textEditingController.text.toString(), webViewController);
      await Future.delayed(Duration(seconds: 3));
      face_BOOK = false;
    }
  }

  void rcg() {
    textEditingController.text = 'https://chat.deepseek.com/';
    search = true;
    loadUrl(textEditingController.text.toString(), webViewController);
  }

  Future<void> loaduniurl({required String uniurlload}) async {
    return loadUrl(uniurlload, webViewController);
  }

  void clearAllData(InAppWebViewController webViewController) async {
    try {
      await CookieManager.instance().deleteAllCookies();

      await webViewController.evaluateJavascript(source: '''
      localStorage.clear();
      sessionStorage.clear();
    ''');

      await webViewController.clearCache();

      await webViewController.evaluateJavascript(source: '''
      if(window.indexedDB) {
        indexedDB.deleteDatabase('your-database-name'); // Add more databases if needed
      }
    ''');
     debugPrint("All data has been cleared!");
    } catch (e) {
     debugPrint("Error clearing data: $e");
    }
  }

  Future<void> downloadFileWithoutPermission({required String url}) async {
    // Request storage permission
    await Permission.storage.request();

    // Initialize MediaStore
    await MediaStore.ensureInitialized();

    // Set the app folder
    MediaStore.appFolder = 'MyAppFolder';

    // Remove query parameters from the URL
    final uri = Uri.parse(url);
    final filename = uri.path.split('/').last;

    // Download the file
    final response = await http.get(uri);

    // Create a temporary file in the app's directory
    final appDir = await getApplicationDocumentsDirectory();
    final tempFile = File('${appDir.path}/$filename');
    await tempFile.writeAsBytes(response.bodyBytes);

    // Move the file to the /storage/emulated/0/Download directory
    final mediaStore = MediaStore();
    await mediaStore.saveFile(
      tempFilePath: tempFile.path,
      dirType: DirType.download,
      dirName: DirName.download,
    );

    // Delete the temporary file
    await tempFile.delete();

   debugPrint('File downloaded successfully: $filename');
  }

  getRecentSearchData() async {
    await srxdb.initializeDatabase();
    List<Map<String, Object?>> map = await srxdb.getAllSearches();

    recentSearches = map.map((e) => RecentsrxModel.toEmp(e)).toList();
  }

  Future<void> addSearch({
    required controller,
    required String nonDEcded,
    required String nedURL,
  }) async {
    try {
      // Use original case URL for storage — never lowercase URLs
      String rawUrl = nonDEcded.trim();
      if (rawUrl.isEmpty ||
          rawUrl == 'about:blank' ||
          rawUrl.startsWith('data:') ||
          rawUrl.startsWith('http://') ||
          rawUrl.startsWith('file://')) return;

      // Build display text — strip search engine prefix
      String searchText = rawUrl;
      final engines = [
        bravese,
        duckduckgose,
        mojeekse,
        startpagese,
        if (customse.trim().isNotEmpty) customse.trim(),
      ];
      for (final engine in engines) {
        if (searchText.contains(engine)) {
          searchText = searchText.replaceFirst(engine, '');
          break;
        }
      }

      // Decode and clean display text
      try {
        searchText = Uri.decodeComponent(searchText);
      } catch (_) {
        searchText = Uri.decodeFull(searchText);
      }
      searchText = searchText
          .replaceAll(RegExp(r'\+'), ' ')
          .replaceAll(RegExp(r'&t=web.*'), '')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();

      // Skip junk
      if (searchText.isEmpty ||
          searchText.contains('=') ||
          searchText.contains('#')) return;

      // Clean for display title
      String cleaned = searchText
          .replaceFirst(RegExp(r'^https?://'), '')
          .replaceFirst(RegExp(r'^www\.'), '')
          .replaceAll(RegExp(r'/+$'), '')
          .trim();

      if (cleaned.isEmpty) return;

      final faviconBytes = await _fetchFaviconBytes(rawUrl, controller);

      final model = RecentsrxModel(
        rsscSearchText: cleaned,
        rsscWebUrl: rawUrl,
        rsscWebIco: faviconBytes,
      );

      // Upsert — if URL exists, delete and re-insert to move to top
      await srxdb.upsertSearch(model);

      // Reload list — ordered by id DESC, newest first
      await getRecentSearchData();
    } catch (e) {
     debugPrint('☣ [RECENT SEARCH] addSearch error: $e');
    }
  }

 Future<Uint8List?> _fetchFaviconBytes(String pageUrl, controller) async {
  final uri = Uri.tryParse(pageUrl);
  if (uri == null || uri.host.isEmpty) return null;
  final host = uri.host;
  final scheme = uri.scheme.isEmpty ? 'https' : uri.scheme;

  final candidates = <String>[];

  // 1. WebView-discovered favicons (can be high-res `<link rel="apple-touch-icon">` etc,
  //    but unreliable in timing/quality — kept first only as a chance for the best case)
  try {
    final favicons =
        await controller.getFavicons().timeout(const Duration(seconds: 2));
    // prefer the largest reported favicon if size info is available
    favicons.sort((a, b) {
      final aSize = (a.width ?? 0) * (a.height ?? 0);
      final bSize = (b.width ?? 0) * (b.height ?? 0);
      return bSize.compareTo(aSize); // descending
    });
    for (final fav in favicons) {
      if (fav.url != null) candidates.add(fav.url.toString());
    }
  } catch (_) {
    // ignore — fall through to other candidates
  }

  // 2. High-quality third-party resolvers FIRST — these serve proper multi-res icons
  //    for major sites (YouTube, etc.) where the site's own favicon.ico is tiny/legacy.
  candidates.add('https://www.google.com/s2/favicons?sz=128&domain=$host');
  candidates.add('https://icons.duckduckgo.com/ip3/$host.ico');

  // 3. Conventional favicon.ico at domain root — LAST, since it's often low-res
  candidates.add('$scheme://$host/favicon.ico');

  const int minAcceptableBytes = 500; // raised from 50 — filters tiny 16x16 icons

  Uint8List? bestSoFar;

  for (final candidateUrl in candidates) {
    try {
      final response = await http
          .get(Uri.parse(candidateUrl))
          .timeout(const Duration(seconds: 3));
      if (response.statusCode == 200 && response.bodyBytes.length > 50) {
        if (response.bodyBytes.length >= minAcceptableBytes) {
          // good enough quality — return immediately
          return response.bodyBytes;
        }
        // keep as fallback in case nothing better is found
        bestSoFar ??= response.bodyBytes;
      }
    } catch (_) {
      continue; // try next candidate
    }
  }
  return bestSoFar;
}

  // String get mainTitle {
  //   Uri parsedUrl = Uri.parse(webViewController.getUrl().toString());
  //   String domain = parsedUrl.host;
  //   List<String> domainParts = domain.split('');
  //   return '${domainParts[domainParts.length - 2]}.${domainParts[domainParts.length - 1]}';
  // }

  String formatFileSize(int fileSize) {
    if (fileSize < 1024) return '$fileSize B';
    if (fileSize < 1048576) return '${(fileSize / 1024).toStringAsFixed(2)} KB';
    if (fileSize < 1073741824) {
      return '${(fileSize / 1048576).toStringAsFixed(2)} MB';
    }
    return '${(fileSize / 1073741824).toStringAsFixed(2)} GB';
  }

  String? fileName;
  int totalSize = 0;
  late bool isCompleted = false;
  int downloadedSize = 0;
  late bool isPaused = false;

  var dsfp;
  // Future<void> onDownloadedStarted({required String fileName}) async {
  //   DownloadingFileModel file = DownloadingFileModel(
  //     fileName: fileName,
  //     fileSize: formatFileSize(totalSize).toString(),
  //     filePath: dsfp ?? 'Download',
  //     isDownloaded: isCompleted,
  //     fileProgress: totalSize,
  //     fileDownloadedSize: downloadedSize.toString(),
  //     isPaused: isPaused,
  //     fileHost: mainTitle,
  //   );

  //   await filedb.insertEmp(file);
  // }

  late bool showclearf = false;
  final Set<String> processedUrls = {};
  bool rClr = true;

  Future<void> netErr(fetchedUrl) async {
    try {
      final result = await InternetAddress.lookup(fetchedUrl);
      connected = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
      rClr = connected;
    } on SocketException {
      connected = false;
      rClr = false;
    }
  }

  String nau = '';
  String nah = '';

  String normalized = '';
  String host = '';

  Future<void> wbau(InAppWebViewController controller) async {
    await controller.evaluateJavascript(source: """
(function(url) {
   document.documentElement.innerHTML = \`
    <html>
    <head>
        <title>Access Denied</title>
        <style>
body{
padding-top:40px;
padding-bottom:40px;
margin:14px;
}
  h4 {font-size:27px; color: black;font-weight:normal; }
  p {color: black;font-size:18px; font-weight:normal; }
  pre {color: white;background-color:red;  font-size:16px; font-weight:normal; }

        </style>
    </head>
  <body align="left">
    <h4 align="left">This ${host} page can’t be found: Reason - Bad Query</h4>
<p>The host you attempted to access was blocked due to a malformed or malicious query in the URL or request. Such queries may contain invalid parameters, encoded payloads, or signatures indicative of exploits like SQL injection, cross-site scripting (XSS), or command injection. Our client-side filtering intercepted the request before transmission, preventing any network activity, server contact, or IP exposure. This local block ensures no data leakage or vulnerability exploitation. The system enforces strict validation to safeguard your device and privacy. If you suspect an error, contact support with the URL for analysis.</p> 
<h4>No webpage was load for the web address: <pre>${normalized}</pre>\n<p>The request for this page was blocked due to a bad query and was not sent to any server, ensuring no IP address or data was leaked. Our system intercepted the request locally before it could reach the host, as the query contained suspicious or malformed parameters that violate security policies. This preemptive block protects your privacy and device from potential threats like malicious scripts or unauthorized data exposure. No network connection was established, and no information was transmitted. If you believe this is an error, contact support with the URL for assistance.
</p></h4> 
</body>


    </html>\`;

        window.stop();

})();
""");
  }

  static const List<String> threatIndicators = [
    // XSS
    "<script", "</script>", "javascript:", "onerror", "onload", "onclick",
    "onmouseover", "alert(",
    "prompt(", "confirm(", "document.cookie", "document.write", "innerhtml",
    "outerhtml",
    "settimeout(", "setinterval(", "function(", "eval(", "srcdoc", "xlink:href",
    "vbscript:",
    "<iframe", "<img", "<object", "<embed", "<svg", "<link", "<meta", "<style",
    "@import",
    "expression(", "data:", "base64,", "src=", "url(", "<form", "<input",
    "<textarea", "<button",
    "<select", "<option", "<video", "<audio", "<source", "<track", "<canvas",
    "<template",

    // SQL Injection
    "' or '1'='1", "\" or \"1\"=\"1", "union select", "drop table",
    "insert into", "delete from",
    "update set", "1; drop table", "1; select *", "xp_cmdshell", "benchmark(",
    "sleep(",
    "pg_sleep(", "load_file(", "into outfile", "information_schema",
    "@@version", "version(",
    "user(", "database(", "admin' --", "concat(", "group_concat(", "char(",
    "hex(", "unhex(",
    "cast(", "convert(", "'--", "'#", "\"#", "\"--", "'/*", "\"/*",

    // Obfuscated / Encoded
    "%3cscript", "%253cscript", "<%73%63%72%69%70%74>", "%2f%2f", "%3a%2f%2f",
    "javascript%3a",
    "%3cimg", "%3ciframe", "%3cmeta", "%3csvg", "%3cobject", "%3cembed",

    // Spoofing / phishing / redirect abuse
    "redirect=", "redir=", "url=", "target=", "dest=", "destination=", "next=",
    "@http", "@https", "@www", "data:text/html,", "data:application,", "phish=",
    "exploit=",
    "fake=", "spoof=", "account-login", "password-reset", "secure-verify",
    "paypal-login",
    "banking-update",
    "login-attention",
    "support-portal"

        // DNS rebinding / local IP / intranet targeting
        "127.0.0.1",
    "localhost",
    "0.0.0.0",
    "169.254.",
    "192.168.",
    "10.",
    "[::1]"
  ];

  final Set<String> suspiciousQueryParams = {
    'redirect',
    'redir',
    'url',
    'target',
    'dest',
    'destination',
    'next',
    'continue'
  };

  String safeDecode(String input) {
    // Step 1: Clean invalid percent encodings
    // Replace '%' not followed by two hex digits with '%25'
    input =
        input.replaceAllMapped(RegExp(r'%(?![0-9A-Fa-f]{2}|$)'), (m) => '%25');

    // Step 2: Attempt to decode the input
    try {
      // Use decodeComponent instead of decodeFull for query strings/search terms
      return Uri.decodeComponent(input);
    } catch (_) {
      // If decoding fails, return the cleaned input
      return input;
    }
  }

  String normalizeInput(String input) {
    // Decode the input
    input = safeDecode(input);

    // Remove empty string replacements (seems unnecessary, but kept for consistency)
    input = input.replaceAll('', '');

    // Custom toLowerCase: only ASCII letters to lowercase, non-ASCII unchanged
    StringBuffer sb = StringBuffer();
    for (int r in input.runes) {
      if (r >= 65 && r <= 90) {
        // A-Z
        sb.writeCharCode(r + 32); // Convert to a-z
      } else {
        sb.writeCharCode(r); // Preserve non-ASCII and other characters
      }
    }
    return sb.toString();
  }

  String cleanInput(String input) {
    // Replace '%' not followed by two hex digits with '%25'
    return input.replaceAllMapped(
        RegExp(r'%(?![0-9A-Fa-f]{2}|$)'), (m) => '%25');
  }

  /// Match any known malicious indicator
  bool matchesThreat(String value) {
    final normalized = normalizeInput(value);
    return threatIndicators.any((pattern) => normalized.contains(pattern));
  }

  /// Detect open redirect tricks
  bool hasRedirectAbuse(Uri uri) {
    for (final key in uri.queryParameters.keys) {
      final val = normalizeInput(uri.queryParameters[key] ?? '');
      final k = key.toLowerCase();
      if (suspiciousQueryParams.contains(k)) {
        if (val.startsWith('//') ||
            val.contains('http') ||
            val.contains('%2f%2f')) {
          return true;
        }
      }
    }
    return false;
  }

  /// Detect private or local IP
  bool isInternalIp(String host) {
    return host == 'localhost' ||
        host == '127.0.0.1' ||
        host == '0.0.0.0' ||
        host.startsWith('192.168.') ||
        host.startsWith('10.') ||
        host.startsWith('169.254.') ||
        host == '[::1]';
  }

  /// MASTER FUNCTION: Load & validate URL
  ///
  ///

// This assumes loadUrl lives on ShieldSettings (or wherever
// shieldSettings.loadUrl is defined — same class used everywhere else in
// the app, e.g. DeepLinkController calls shieldSettings.loadUrl(url, ctrl)).

// Add this import at the top of that file (adjust path if ShieldSettings
// lives elsewhere):

// import 'package:get/get.dart';
// import 'package:pesums/backend_work/licance_getx_controller.dart';

// Then change loadUrl from:

//   Future<void> loadUrl(String value, InAppWebViewController? ctrl) async {
//     achilles.currentUrl.value = '';
//     achilles.callbacks.value = true;

//     if (value == 'new tab') {
//       if (ctrl == null) return;
//       await ctrl.loadUrl(urlRequest: URLRequest(url: WebUri('')));
//       return;
//     }

// if(!value.contains('.')){
//  debugPrint('!value.contains  wtf $value');
//   return;
// }
//     loadpagenow = true;
//     value = value.trim();

// To:

//   Future<void> loadUrl(String value, InAppWebViewController? ctrl) async {
//     achilles.currentUrl.value = '';
//     achilles.callbacks.value = true;

//     if (value == 'new tab') {
//       if (ctrl == null) return;
//       await ctrl.loadUrl(urlRequest: URLRequest(url: WebUri('')));
//       return;
//     }

// if(!value.contains('.')){
//  debugPrint('!value.contains  wtf $value');
//   return;
// }

//     // ── License/trial gate ──────────────────────────────────────────
//     // Single checkpoint for every real navigation this app makes
//     // (submit search, deep link, and anything else that funnels
//     // through loadUrl). 'new tab' and malformed input above are NOT
//     // real navigations to a destination, so they're intentionally
//     // checked BEFORE this point, not gated.
//     //
//     // canNavigate() reads the CURRENT state from local db-backed
//     // memory (LicenseController.accessState / expiredAccessAcknowledged),
//     // no network call here — this must stay instant, submit-search is
//     // not the place to add a network round trip.
//     //
//     // If blocked: we deliberately do NOT show a popup/dialog here.
//     // PageHome already renders ChooseAccessScreen automatically
//     // whenever accessState is needsDecision, or expiredOpen and not
//     // yet acknowledged — so the correct decision screen is already
//     // one rebuild away. We just stop this specific load from
//     // happening; the existing Obx in PageHome takes care of the rest
//     // whenever this state is active, since PageHome is always what's
//     // showing the tab that triggered this load in the first place.
//     final license = Get.find<LicenseController>();
//     if (!license.canNavigate()) {
//      debugPrint('[license] blocked navigation to "$value" — expired/no decision');
//       return;
//     }

//     loadpagenow = true;
//     value = value.trim();

// Nothing else in loadUrl changes — everything below (URI parsing, threat
// matching, achilles.applyHostSettings, the actual ctrl.loadUrl call at
// the end) stays exactly as it is.
void trace(String tag, [String extra = '']) {
  final t = DateTime.now();
 debugPrint('⏱ ${t.minute}:${t.second}.${t.millisecond} | $tag | $extra');
}


// ===== STEP 4: replace your whole loadUrl with this =====







String rCLs(String host) {
  final safeHost = const HtmlEscape().convert(host);
  return """<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>
  html,body{height:100%;margin:0;background:#fff;color:#757575;}
  body{display:flex;align-items:center;justify-content:center;
       font-family:monospace;
       }
  .wrap{max-width:420px;padding:24px;box-sizing:border-box;width:100%;}
  .icon{display:block;width:72px;height:72px;margin:0 0 16px;}
  h2{margin:0 0 12px;font-size:20px;font-weight:600;color:#616161;}
  p{margin:0;font-size:15px;line-height:1.6;word-break:break-word;}
  .host{color:#FF6D00;font-weight:600;font-family:'Courier New',Courier,monospace;}
</style>
</head>
<body>
  <div class="wrap">
    <svg class="icon" viewBox="0 0 64 64" xmlns="http://www.w3.org/2000/svg" fill="none" stroke="#9E9E9E" stroke-width="3" stroke-linecap="round" stroke-linejoin="round">
      <path d="M14 6h24l12 12v36a4 4 0 0 1-4 4H14a4 4 0 0 1-4-4V10a4 4 0 0 1 4-4z"/>
      <path d="M38 6v12h12"/>
      <path d="M18 28h20M18 36h12"/>
      <circle cx="46" cy="46" r="11" fill="#FF6D00" stroke="#fff" stroke-width="3"/>
      <path d="M46 40v7" stroke="#fff"/>
      <circle cx="46" cy="52" r="0.5" fill="#fff" stroke="#fff" stroke-width="2.5"/>
    </svg>
    <h2>Can't load page</h2>
    <p>Really can't load <span class="host">$safeHost</span> right now.</p>
  </div>
</body>
</html>""";
}





Future<void> loadUrl(String value, InAppWebViewController? ctrl) async {
  trace('loadUrl', value);
  value = value.trim();
  achilles.currentUrl.value = '';
  achilles.callbacks.value = true;

  if (value == 'new tab') {
    if (ctrl == null) return;
    await ctrl.loadUrl(urlRequest: URLRequest(url: WebUri('')));
    return;
  }

  if (!value.contains('.')) {
   debugPrint('!value.contains  wtf $value');
    return;
  }

  if (value.contains('mail.google.com')) {
   debugPrint('GMAIL SITE IS LOADING $value');
    ctrl?.loadData(
      data: rCLs(value),
      historyUrl: WebUri(value),
    );
    textEditingController.text = value;
    value = '';
    return;
  }

  // build the final URL first, so we can compare it
  Uri uri;
  try {
    uri = Uri.parse(value);
    if (!uri.hasScheme) uri = Uri.parse('https://$value');
  } catch (_) {
   debugPrint('🚫 INVALID URI: $value');
    return;
  }
  final target = uri.toString();

  try {
    // final gate = await _runGate(uri);

    // if (gate == GateResult.noInternet) {
    //   Fluttertoast.showToast(msg: 'Please connect to internet');
    //   return;
    // }
    // if (gate == GateResult.licenseServerUnreachable) {
    //   Fluttertoast.showToast(
    //       msg: 'Cannot verify license. Check your connection and try again.');
    //   return;
    // }
    // if (gate == GateResult.notLicensed) {
    //   achilles.currentUrl.value = value;
    //   Fluttertoast.showToast(msg: 'License is not activated');
    //   final ctx = Get.context;
    //   if (ctx != null) {
    //     SystemChannels.textInput.invokeMethod('TextInput.hide');
    //     await NavigationBlockedDialog.show(ctx);
    //   }
    //   SystemChannels.textInput.invokeMethod('TextInput.hide');
    //   achilles.currentUrl.value = '';
    //   return;
    // }

    loadpagenow = true;

    final host = uri.host;
    if (host.isNotEmpty) {
      await achilles.applyHostSettings(host);
      achilles.blockcounter.value = 0;
    }

    achilles.safeReload = false;
   debugPrint('✅ SAFE TO LOAD: $target');

    if (ctrl == null) return;

    await ctrl.loadUrl(urlRequest: URLRequest(url: WebUri(target)));

    hOSTOPSITE = target;
    search = true;
    userissearching = false;
  } finally {}
}








// ===== LICENSE GATE: check once, then trust it for 101 minutes =====

// static final Stopwatch _gateClock = Stopwatch(); // ignores the phone's date/time
// static bool _gatePassed = false;
// static Future<GateResult>? _gateInFlight;

// static bool get _gateFresh =>
//     _gatePassed &&
//     _gateClock.isRunning &&
//     _gateClock.elapsed < const Duration(minutes: 101);

// Call this whenever the license changes (activated, removed, expired, logout)
// static void gateForget() {
//   _gatePassed = false;
//   _gateClock
//     ..stop()
//     ..reset();
// }

// "Do I get any HTTP answer from this host?" (even a 404 counts as reachable)
// Future<bool> _reach(String originUrl) async {
//   try {
//     final r = await http
//         .head(Uri.parse(originUrl))
//         .timeout(const Duration(seconds: 6));
//     return r.statusCode < 500;
//   } catch (_) {
//     return false;
//   }
// }

// Future<GateResult> _runGate(Uri uri) {
//   if (_gateFresh) return Future.value(GateResult.ok);
//   return _gateInFlight ??=
//       _gateCheck(uri).whenComplete(() => _gateInFlight = null);
// }

// Future<GateResult> _gateCheck(Uri uri) async {
//   // spinner appears only if the check takes more than 0.3 s (no flicker)
//   bool done = false;
//   bool shown = false;
//   Future.delayed(const Duration(milliseconds: 300), () {
//     if (done) return;
//     shown = true;
//     Get.dialog(
//       barrierColor: Colors.transparent,
//       Center(
//         child: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
//           decoration: BoxDecoration(
//             color: const Color.fromARGB(0, 255, 255, 255),
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: const Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               CircularProgressIndicator(
//                 color: Color.fromARGB(255, 255, 76, 27),
//                 backgroundColor: Colors.transparent,
//               ),
//               SizedBox(height: 16),
//               Text('Checking license…',
//                   style: TextStyle(
//                       decoration: TextDecoration.none,
//                       color: Color.fromARGB(255, 255, 76, 27),
//                       fontFamily: 'BBQ',
//                       fontSize: 16,
//                       wordSpacing: 4,
//                       letterSpacing: -4,
//                       fontWeight: FontWeight.w600)),
//             ],
//           ),
//         ),
//       ),
//       barrierDismissible: false,
//     );
//   });

//   bool allowed = false;
//   bool threw = false;
//   try {
//     allowed = await Get.find<LicenseController>().canNavigate();
//   } catch (_) {
//     threw = true;
//   } finally {
//     done = true;
//     // close the spinner only if WE opened it
//     if (shown && (Get.isDialogOpen ?? false)) Get.back();
//   }

//   if (allowed && !threw) {
//     _gatePassed = true;
//     _gateClock
//       ..reset()
//       ..start();
//     return GateResult.ok;
//   }

//   // The license check did NOT pass. Only now find out why (both probes at once).
//   final host = uri.host;
//   final origin = '${uri.scheme == 'http' ? 'http' : 'https'}://$host/';
//   final r = await Future.wait<bool>([
//     _reach(_licenseHost),
//     host.isNotEmpty ? _reach(origin) : Future.value(false),
//   ]);
//   if (!r[0]) {
//     return r[1] ? GateResult.licenseServerUnreachable : GateResult.noInternet;
//   }
//   return threw ? GateResult.licenseServerUnreachable : GateResult.notLicensed;
// }











// Future<bool> _hasInternetConnection(String target) async {
//   try {
//     final response = await http
//         .head(Uri.parse('https://www.kernel.org'))
//         .timeout(const Duration(seconds: 12));
//         if(response.statusCode < 500){
//           return true;
//         }else{
//           final response = await http
//         .head(Uri.parse(target))
//         .timeout(const Duration(seconds: 12));
//         return response.statusCode < 500;
//         }
    
    
//   } catch (_) {
//     return false;
//   }
// }







  void runTask1() {
    Future.delayed(const Duration(seconds: 3), () {
     debugPrint("Task 1 runs after 3 seconds");
      runTask2();
    });
  }

  void runTask2() {
    Future.delayed(const Duration(seconds: 3), () {
     debugPrint("Task 2 runs after 3 seconds");
      runTask3();
    });
  }

  void runTask3() {
    Future.delayed(const Duration(seconds: 3), () {
     debugPrint("Task 3 runs after 3 seconds");
    });
  }

  void startTasks() {
    runTask1();
  }

  List<PrivateTabsmd> privatepestabs = List.empty(growable: true);
  final PrivateTabsDatabase privatetabsdb = PrivateTabsDatabase();

  Future<void> getDataFromPrivateTabs() async {
    await privatetabsdb.initializeDatabase();

    List<Map<String, Object?>> map = await privatetabsdb.getEmpList();
    for (int i = 0; i < map.length; i++) {
      privatepestabs.add(PrivateTabsmd.toEmp(map[i]));
    }
    isLoading = false;
  }

  bool isFirstRun = true;

  bool isKeyboardVisible = false;

  final Rx<DateTime?> lastVisitTime = Rx<DateTime?>(null);
  String? _currentHost;

  final RxInt _tick = 0.obs;

  void _startDisplayTimer() {
    Timer.periodic(const Duration(minutes: 1), (_) {
      _tick.value++;
    });
  }

  Future<void> saveVisit(String? url) async {
    if (url == null) return;
    final host = Uri.tryParse(url)?.host;
    if (host == null || host.isEmpty) return;
    await VisitDB.saveVisit(host);
    lastVisitTime.value = DateTime.now();
  }

  Future<void> loadVisit(String? url) async {
    if (url == null) return;
    final host = Uri.tryParse(url)?.host;
    if (host == null || host.isEmpty) return;
    lastVisitTime.value = await VisitDB.getLastVisit(host);
  }

  Future<void> handleVisit(String? url) async {
    if (url == null) return;
    final host = Uri.tryParse(url)?.host;
    if (host == null || host.isEmpty) return;

    if (_currentHost != host) {
      // new host — load previous visit time first, then save new
      lastVisitTime.value = await VisitDB.getLastVisit(host);
      await VisitDB.saveVisit(host);
      _currentHost = host;
    }
    // same host refresh — do nothing, keep existing lastVisitTime
  }

  String get displayText {
    _tick.value; // just reading it makes Obx track it
    final last = lastVisitTime.value;
    if (last == null)
      return languageManager.translations['visitesitetime'] ?? "Just now";
    final diff = DateTime.now().difference(last);
    if (diff.inSeconds < 60)
      return languageManager.translations['visitesitetime'] ?? "Just now";
    if (diff.inMinutes < 60)
      return languageManager.translations['lastvisitime'] ??
          "Last visited site ${diff.inMinutes} mins ago";
    if (diff.inHours < 24)
      return languageManager.translations['lastvisitime'] ??
          "Last visited site ${diff.inHours} hours ago";
    if (diff.inDays < 7)
      return languageManager.translations['lastvisitime'] ??
          "Last visited site ${diff.inDays} days ago";
    if (diff.inDays < 30)
      return languageManager.translations['lastvisitime'] ??
          "Last visited site ${diff.inDays ~/ 7} weeks ago";
    if (diff.inDays < 365)
      return languageManager.translations['lastvisitime'] ??
          "Last visited site ${diff.inDays ~/ 30} months ago";
    return languageManager.translations['lastvisitime'] ??
        "Last visited site ${diff.inDays ~/ 365} years ago";
  }

  void stopTimer() {
    timer?.cancel();
  }

  // Reset the timer
  void resetTimer() {
    elapsedTimeInSeconds = 0;
    stopTimer();
  }

  int get elapsedTimeInMinutes {
    return elapsedTimeInSeconds ~/ 60;
  }

  void startTimer() {
    timer = Timer.periodic(Duration(seconds: 1), (timer) {
      elapsedTimeInSeconds++;
      aboutblank();
    });
  }

  Future<void> bookmarkInserting(controller) async {
    try {
      // ---------------------------
      // 1. Collect favicon
      // ---------------------------
      Uint8List? faviconBytes;
      try {
        final favicons = await controller.getFavicons();
        if (favicons != null && favicons.isNotEmpty) {
          for (final fav in favicons) {
            final url = fav.url.toString();
            if (url == null) continue;

            try {
              final response = await http.get(Uri.parse(url));
              if (response.statusCode == 200) {
                faviconBytes = response.bodyBytes;
                break;
              }
            } catch (e) {
             debugPrint('⚠️ Failed to fetch favicon $url: $e');
            }
          }
        }
      } catch (e) {
       debugPrint('⚠️ Favicons error: $e');
      }

      // ---------------------------
      // 2. Collect title and URL
      // ---------------------------
      String? title;
      String? currentUrl;
      try {
        title = await controller.getTitle();
      } catch (e) {
       debugPrint('⚠️ Title error: $e');
      }
      try {
        currentUrl = (await controller.getUrl())?.toString();
      } catch (e) {
       debugPrint('⚠️ URL error: $e');
      }

      // ---------------------------
      // 3. Sanitize
      // ---------------------------
      if (title == null || currentUrl == null) {
       debugPrint("⚠️ Skipping bookmark insert — title or URL is null");
        return;
      }

      // ---------------------------
      // 4. Save to DB
      // ---------------------------
      final bookmark = Bookmark(
        url: currentUrl.trim(),
        name: title.trim(),
        favico: faviconBytes,
      );

      await bookmarkDB.insertEmp(bookmark);
      Fluttertoast.showToast(msg: "Bookmark Saved: $title");

     debugPrint("✅ Bookmark inserted: $currentUrl");
    } catch (e, st) {
     debugPrint('⚠️ bookmarkInserting error: $e');
     debugPrint(st.toString());
    }
  }

  List<RecentsrxModel> recentSearches = [];

  void tWebUri() {
    if (textEditingController.text.contains("Instance of 'Future<WebUri?>'")) {
      textEditingController.clear();
    }
  }

  void aboutblank() {
    if (textEditingController.text.contains('about:blank')) {
      textEditingController.clear();
    }
  }

  static const platform = MethodChannel('shortcut_channel');
  static const onShortcutTapped = MethodChannel('onShortcutTapped');

  final TextEditingController shortcutTitle = TextEditingController();

  Future<void> handleShortcutAction(InAppWebViewController controller) async {
    try {
      if (!shieldSettings.initialLinkConsumed) {
        shieldSettings.initialLinkConsumed = true;
        final url = await platform.invokeMethod('getShortcutUrl') as String?;
        if (url.toString().contains('.')) {
         debugPrint('getShortcutUrl LOAD $url');
          loadUrl(url.toString(), controller);
        }
      }
    } catch (e) {
     debugPrint("Error handling shortcut action: $e");
    }
  }

  Future<void> createShortcut({
    required bool isDynamic,
    required String title,
    required String url,
    Uint8List? favicon,
  }) async {
    try {
      final method =
          isDynamic ? 'createDynamicShortcut' : 'createLegacyShortcut';
      final iconBase64 = favicon != null ? base64Encode(favicon) : null;
      final args = {
        "title": title.trim(),
        "url": url,
        "iconBase64": iconBase64,
      };

      final result = await platform.invokeMethod(method, args);
      Fluttertoast.showToast(msg: "Shortcut created: $result");
    } catch (e) {
      Fluttertoast.showToast(msg: "Failed to create shortcut: $e");
    }
  }

  void initNotifications() async {
    var androidInitializationSettings =
        AndroidInitializationSettings('ic_launcher_foreground');
    var initializationSettings = InitializationSettings(
      android: androidInitializationSettings,
    );
    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: onSelectNotification,
    );
  }

  Future<void> onSelectNotification(
      NotificationResponse notificationResponse) async {
    closePRIVATEtabs();
  }

  void showNotification() async {
    var androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'private_tabs_channel',
      'Close Private tabs',
      importance: Importance.low,
      priority: Priority.low,
      ongoing: true, // Make the notification sticky
    );
    var platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );
    await flutterLocalNotificationsPlugin.show(
      0,
      'Private tabs',
      'Close all Private tabs',
      platformChannelSpecifics,
    );
  }

  Future<void> closePRIVATEtabs() async {
    await privatetabsdb.initializeDatabase();
    await privatetabsdb.deleteAll();
    icRp();
  }
}
enum GateResult { ok, noInternet, licenseServerUnreachable, notLicensed }