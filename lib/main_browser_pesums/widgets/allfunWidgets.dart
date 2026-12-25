// ignore_for_file: file_names, unused_element, use_build_context_synchronously, deprecated_member_use, sized_box_for_whitespace, unrelated_type_equality_checks, non_constant_identifier_names, body_might_complete_normally_catch_error

import 'package:pesums/pesums_color.dart';
import 'dart:io';

import 'package:android_intent_plus/android_intent.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// import 'package:r/serdart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:just_the_tooltip/just_the_tooltip.dart';
import 'package:path/path.dart' as p;

import 'package:path/path.dart';
import 'package:http/http.dart' as http;
import 'package:media_store_plus/media_store_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pesums/AppLangChangFung/applangchangfund.dart';
import 'package:pesums/Private_Tabs/privatedatabaseoTabs.dart';
import 'package:pesums/Tabs/databaseoTabs.dart';
import 'package:pesums/Tabs/support.dart';
import 'package:pesums/achilles/achilles.dart';

import 'package:pesums/book_marks/code/all_book_marks.dart';

import 'package:pesums/getX/agxc.dart';

import 'package:pesums/main.dart';
import 'package:pesums/main_browser_pesums/logics/searchengines.dart';
import 'package:pesums/main_browser_pesums/logics/shield_settings.dart';
import 'package:pesums/main_browser_pesums/main_pb_class/pesumsbrowser.dart';

import 'package:pesums/password_manager/password_manager.dart';
import 'package:pesums/perfectDownloader/iface.dart';
import 'package:pesums/perfectDownloader/perfectdownloader.dart';
import 'package:pesums/recent_searching_shortcut/databaserecentsearch.dart';
import 'package:pesums/settings/settingpagecontroling.dart';
import 'package:pesums/settings/settings_db/settings_db.dart';
import 'package:pesums/sqfLite_History/historyView.dart';
import 'package:share_plus/share_plus.dart';

import '../logics/logicscodesdb.dart';

class PesumsBrowserDailogs extends GetxController {
  final RxBool canGoBack = false.obs;
  final RxBool canGoForward = false.obs;
  final RxBool hasUrl = false.obs;

  Future<void> loadNavState(InAppWebViewController controller) async {
    canGoBack.value = await controller.canGoBack();
    canGoForward.value = await controller.canGoForward();
    final url = (await controller.getUrl())?.toString() ?? '';
    if (url != "about:blank" && url.isNotEmpty) {
      hasUrl.value = true;
    } else {
      hasUrl.value = false;
    }
  }

  final nav = Get.find<NavController>();
  final tabsGETXC = Get.find<TabsmsController>();

  late Achilles achilles;

  late PrivateTabsDatabase privatetabsdb;
  late TabsDatabase myDatabaseTabsms;
  late RecentSearchingShortcutsdatabase srxdb;
  late ShieldSettings shieldSettings;
  PAS? _pas;
  PAS get pas => _pas ??= Get.find<PAS>();

  @override
  void onInit() {
    super.onInit();
    loadSettings();
    achilles = Get.find<Achilles>();
    shieldSettings = Get.find<ShieldSettings>();
    privatetabsdb = Get.find<PrivateTabsDatabase>();
    myDatabaseTabsms = Get.find<TabsDatabase>();
    srxdb = Get.find<RecentSearchingShortcutsdatabase>();
    shieldSettings = Get.find<ShieldSettings>();
  }

  final CustomSearchEngineasDefault cfse = CustomSearchEngineasDefault();

  List<Csem> xLocsem = List.empty(growable: true);

  Future<List<Csem>> xXxLocsem() async {
    await cfse.initializeDatabase();
    List<Map<String, Object?>> map = await cfse.getEmpList();
    return map.map((e) => Csem.toEmp(e)).toList();
  }

  int? selectthisvalue;
  final SettingsDatabase _settingsDatabase = SettingsDatabase();
  final TextEditingController uRLController = TextEditingController();
  void loadSettings() async {
    final selectedSearchEngine =
        await _settingsDatabase.getSelectedSearchEngine();

    selectthisvalue = selectedSearchEngine;
  }

  bool changiNGsearCHenginES = false;

  void updateSearchEngine(int value) async {
    await _settingsDatabase.updateSelectedSearchEngine(value);
    if (selectthisvalue != value) {
      selectthisvalue = value;
      update();
    }
    // if already correct, don't overwrite and don't rebuild
  }

  final ShieldSettingsx shieldSettingsx = ShieldSettingsx();

  final settingsDatabase = SettingsDatabase();

  // PesumsSearchEngine searchenginesettings = Get.find();

  LanguageManager get languageManager => Get.find<LanguageManager>();
  final downloadManager = Get.find<DownloadManager>();

  // bool viewBlockingTrackersandads = false;
  // bool blockFingerprinting = false;
  // bool forgetMeWhenICloseThisSite = false;
  // bool blockScript = false;
  // int? adsAndTrackersSelectingValue;
  // bool dekstop = false;
  // bool pesumsSHIELD = false;
  // int? cookiesSelectingValue;

  void icRp(BuildContext context) {
    while (Navigator.canPop(context)) {
      Navigator.of(context).pop();
    }
  }

  buildDte() {
    return ScaffoldMessenger.of(context as BuildContext).showSnackBar(SnackBar(
      padding: EdgeInsets.fromLTRB(0, 0, 0, 60),
      duration: Duration(seconds: 4),
      content: Container(
        padding: EdgeInsets.all(2),
        decoration: BoxDecoration(
            color: Color.fromARGB(255, 222, 222, 222).pt,
            borderRadius: BorderRadius.circular(33)),
        alignment: Alignment.center,
        child: Text(
          languageManager.translations['copied'] ?? 'Copied',
          style: TextStyle(
              overflow: TextOverflow.ellipsis,
              color: Color(0xFF131313).pt,
              fontFamily: 'OCRF',
              fontSize: 13),
        ),
      ),
      width: 68,
      behavior: SnackBarBehavior.floating,
      backgroundColor: Color(0x00FFFFFF).pt,
      elevation: 0,
    ));
  }

  Future<void> requestIgnoreBatteryOptimizations() async {
    final AndroidIntent intent = AndroidIntent(
      action: 'android.settings.IGNORE_BATTERY_OPTIMIZATION_SETTINGS',
    );
    await intent.launch();
  }

  Future<void> downloadFile({required String url}) async {
    // Check if storage permission is required
    final status = await Permission.storage.status;

    if (status.isDenied) {
      final permissionStatus = await Permission.storage.request();

      if (permissionStatus.isGranted) {
        await _downloadFile(url);
      } else {
        debugPrint('Storage permission denied!');
      }
    } else {
      await _downloadFile(url);
    }
  }

  Future<void> _downloadFile(String url) async {
    await MediaStore.ensureInitialized();

    MediaStore.appFolder = '/';

    // Download the file
    final http.Response response = await http.get(Uri.parse(url));

    // Get the file name
    final String fileName = p.basename(Uri.parse(url).path);

    // Create a temporary file
    final Directory tempDir = await getApplicationDocumentsDirectory();
    final File tempFile = File('${tempDir.path}/$fileName');

    // Write the file
    await tempFile.writeAsBytes(response.bodyBytes);

    // Create a MediaStore instance
    final MediaStore mediaStore = MediaStore();

    // Add the file to the MediaStore
    await mediaStore.saveFile(
      tempFilePath: tempFile.path,
      dirType: DirType.download,
      dirName: DirName.download,
    );
  }

  Future<void> showCustomMenu(
    BuildContext context,
    InAppWebViewHitTestResult hitTestResult,
    controller,
  ) async {
    String? data = hitTestResult.extra;
    if (data == null || data.isEmpty) return;

    String truncatedText =
        data.length > 40 ? "${data.substring(0, 40)}..." : data;

    final bool isImage =
        hitTestResult.type == InAppWebViewHitTestResultType.IMAGE_TYPE;

    final bool isLink =
        hitTestResult.type == InAppWebViewHitTestResultType.SRC_ANCHOR_TYPE;

    final bool isImageLink = hitTestResult.type ==
        InAppWebViewHitTestResultType.SRC_IMAGE_ANCHOR_TYPE;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white.pt,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // handle
            Container(
              margin: const EdgeInsets.only(top: 10, bottom: 6),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFDDDDDD).pt,
                borderRadius: BorderRadius.circular(10),
              ),
            ),

            // header - show image if it's an image or image+link
            if (isImage || isImageLink)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(0),
                      child: Image.network(
                        data,
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => SvgPicture.asset(
                          'img/image-svgrepo-com.svg',
                          height: 18,
                          color: Color(0xFF888888).pt,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        truncatedText,
                        style: TextStyle(
                          fontFamily: 'OCRF',
                          fontSize: 13,
                          color: Color(0xFF666666).pt,
                          decoration: TextDecoration.none,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(
                  children: [
                    SvgPicture.asset(
                      'img/unlink-chain-svgrepo-com.svg',
                      height: 18,
                      color: const Color(0xFF888888).pt,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        truncatedText,
                        style: TextStyle(
                          fontFamily: 'OCRF',
                          fontSize: 13,
                          color: Color(0xFF666666).pt,
                          decoration: TextDecoration.none,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),

            Divider(height: 16, thickness: 0.5, color: Color(0xFFEEEEEE).pt),

            // actions
            if (isImage) ...[
              // Pure image (not a link)
              _menuItemWithSvg(
                  context, 'img/copy-svgrepo-com (copy).svg', "Copy image link",
                  () {
                Clipboard.setData(ClipboardData(text: data));
                Fluttertoast.showToast(msg: "Copied");
                Navigator.of(context).pop();
              }),
              _menuItemWithSvg(
                  context, 'img/download-alt-svgrepo-com.svg', "Download image",
                  () async {
                Navigator.of(context).pop();
                await downloadManager.downloadFile(url: data);
              }),
              _menuItemWithSvg(
                  context, 'img/shadowsocks-svgrepo-com.svg', "Share image",
                  () {
                Navigator.of(context).pop();
                Share.share(data);
              }),
            ] else if (isImageLink) ...[
              // Image that is also a link
              _menuItemWithSvg(
                  context, 'img/copy-svgrepo-com (copy).svg', "Copy image link",
                  () {
                Navigator.of(context).pop();
                Clipboard.setData(ClipboardData(text: data));
                Fluttertoast.showToast(msg: "Copied");
              }),
              _menuItemWithSvg(
                  context, 'img/download-alt-svgrepo-com.svg', "Download image",
                  () async {
                Navigator.of(context).pop();
                await downloadManager.downloadFile(url: data);
              }),
              _menuItemWithSvg(
                  context, 'img/website-click-svgrepo-com.svg', "Open link",
                  () {
                Navigator.of(context).pop();
                controller.loadUrl(
                  urlRequest: URLRequest(url: WebUri(data)),
                );
              }),
              _menuItemWithSvg(
                  context, 'img/shadowsocks-svgrepo-com.svg', "Share", () {
                Navigator.of(context).pop();
                Share.share(data);
              }),
            ] else if (isLink) ...[
              // Pure link (text link)
              _menuItemWithSvg(
                  context, 'img/copy-svgrepo-com (copy).svg', "Copy link", () {
                Navigator.of(context).pop();
                Clipboard.setData(ClipboardData(text: data));
                Fluttertoast.showToast(msg: "Copied");
              }),
              _menuItemWithSvg(
                  context, 'img/website-click-svgrepo-com.svg', "Open link",
                  () {
                Navigator.of(context).pop();
                controller.loadUrl(
                  urlRequest: URLRequest(url: WebUri(data)),
                );
              }),
              _menuItemWithSvg(
                  context, 'img/shadowsocks-svgrepo-com.svg', "Share link", () {
                Navigator.of(context).pop();
                Share.share(data);
              }),
              // _menuItemWithSvg(context, 'img/download-alt-svgrepo-com.svg',
              //     "Add to homescreen", () async {
              //   Navigator.of(context).pop();
              //   if (!context.mounted) return;
              //   await addshortcuttohomecreenanylink(context, controller, data);
              // }),
              _menuItemWithSvg(
                  context, 'img/download-alt-svgrepo-com.svg', "Download", () {
                Navigator.of(context).pop();
                downloadManager.downloadFile(url: data);
              }),
            ] else ...[
              // Fallback for any other type
              _menuItemWithSvg(
                  context, 'img/copy-svgrepo-com (copy).svg', "Copy", () {
                Navigator.of(context).pop();
                Clipboard.setData(ClipboardData(text: data));
                Fluttertoast.showToast(msg: "Copied");
              }),
              _menuItemWithSvg(
                  context, 'img/website-click-svgrepo-com.svg', "Open link",
                  () {
                Navigator.of(context).pop();
                controller.loadUrl(
                  urlRequest: URLRequest(url: WebUri(data)),
                );
              }),
              _menuItemWithSvg(
                  context, 'img/download-alt-svgrepo-com.svg', "Download", () {
                Navigator.of(context).pop();
                downloadManager.downloadFile(url: data);
              }),
              _menuItemWithSvg(
                  context, 'img/shadowsocks-svgrepo-com.svg', "Share", () {
                Navigator.of(context).pop();
                Share.share(data);
              }),
            ],

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

// NEW: Helper function for menu items with SVG icons
  Widget _menuItemWithSvg(
      BuildContext context, String svgPath, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Row(
          children: [
            SvgPicture.asset(
              svgPath,
              height: 24,
              color: const Color(0xFF2C2C2C).pt,
            ),
            const SizedBox(width: 16),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF2C2C2C).pt,
                fontFamily: 'OCRF',
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget _menuItem(
  //     BuildContext context, IconData icon, String label, VoidCallback onTap) {
  //   return ListTile(
  //     onTap: () {
  //       Navigator.pop(context);
  //       onTap();
  //     },
  //     leading: Icon(icon, color: const Color(0xFF2A2A2A), size: 22),
  //     title: Text(
  //       label,
  //       style: const TextStyle(
  //         fontFamily: 'OCRF',
  //         fontSize: 16,
  //         color: Color(0xFF1A1A1A),
  //         decoration: TextDecoration.none,
  //         fontWeight: FontWeight.w500,
  //       ),
  //     ),
  //   );
  // }

  Future<Object?> mENUMoRVERT(BuildContext context, controller) async {
    return await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: const Color.fromARGB(0, 255, 255, 255),
      transitionDuration: Duration.zero,
      pageBuilder: (ctx, anim1, anim2) {
        return StatefulBuilder(builder: (context, setState) {
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).pop(),
            child: Material(
              color: Colors.transparent,
              child: Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    Navigator.of(context).pop();
                  }, // absorb — don't close on inner tap
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(0, 84, 9, 36),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {},
                        child: Container(
                          width: 261,
                          height: 514,
                          decoration: BoxDecoration(
                            border: Border.all(
                                color:
                                    const Color.fromARGB(255, 182, 182, 182).pt,
                                width: 0.6),
                            color: const Color.fromARGB(255, 255, 255, 255).pt,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Color.fromARGB(3, 255, 255, 255).sh,
                                offset: Offset(2, 4),
                                blurRadius: 2,
                              ),
                            ],
                          ),
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(1, 0, 1, 0),
                            physics: const BouncingScrollPhysics(),
                            children: [
                              // ── Top icon row ─────────────────────────────────
                              Center(
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(0, 1, 0, 0),
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    physics: BouncingScrollPhysics(),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Obx(() => IconButton(
                                              onPressed: canGoForward.value
                                                  ? () {
                                                      achilles.smartNav(
                                                          controller,
                                                          forward: true);
                                                      FocusScope.of(context)
                                                          .unfocus();
                                                      Navigator.of(context)
                                                          .pop();
                                                    }
                                                  : null,
                                              icon: Transform.rotate(
                                                angle: 55,
                                                child: SvgPicture.asset(
                                                  'img/2.svg',
                                                  height: 24,
                                                  color: canGoForward.value
                                                      ? Colors.black.pt
                                                      : Colors.grey.pt
                                                          .withOpacity(0.4),
                                                ),
                                              ),
                                            )),
                                        const SizedBox(width: 6),
                                        Obx(
                                          () => IconButton(
                                            onPressed: hasUrl.value
                                                ? () {
                                                    shieldSettings
                                                        .bookmarkInserting(
                                                            controller);
                                                  }
                                                : null,
                                            icon: SvgPicture.asset('img/b1.svg',
                                                color: hasUrl.value
                                                    ? Colors.black.pt
                                                    : Colors.grey.pt
                                                        .withOpacity(0.4),
                                                height: 27),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Obx(() => IconButton(
                                              onPressed: hasUrl.value
                                                  ? () async {
                                                      shieldSettings.trace(
                                                          'Button press');

                                                      Navigator.of(context)
                                                          .pop();
                                                      await achilles
                                                          .reloadWithCurrentSettings(
                                                              controller);
                                                      await achilles
                                                          .applyUserScripts(
                                                              controller);
                                                      controller.reload();
                                                    }
                                                  : null,
                                              icon: Transform.rotate(
                                                angle: 55,
                                                child: SvgPicture.asset(
                                                  'img/4.svg',
                                                  height: 24,
                                                  color: hasUrl.value
                                                      ? Colors.black.pt
                                                      : Colors.grey.pt
                                                          .withOpacity(0.4),
                                                ),
                                              ),
                                            )),
                                        const SizedBox(width: 6),
                                        Obx(() => IconButton(
                                              onPressed: canGoBack.value
                                                  ? () {
                                                      achilles.smartNav(
                                                          controller,
                                                          forward: false);
                                                      FocusScope.of(context)
                                                          .unfocus();
                                                      Navigator.of(context)
                                                          .pop();
                                                    }
                                                  : null,
                                              icon: Transform.rotate(
                                                angle: -55,
                                                child: SvgPicture.asset(
                                                  'img/2.svg',
                                                  height: 24,
                                                  color: canGoBack.value
                                                      ? Colors.black.pt
                                                      : Colors.grey.pt
                                                          .withOpacity(0.4),
                                                ),
                                              ),
                                            )),
                                        // const SizedBox(width: 6),
                                        // IconButton(
                                        //   onPressed: () {
                                        //     Navigator.of(context).pop();
                                        //   },
                                        //   icon: SvgPicture.asset('img/3.svg',
                                        //       height: 27),
                                        // ),
                                        const SizedBox(width: 6),
                                        IconButton(
                                          onPressed: hasUrl.value
                                              ? () async {
                                                  final title = await controller
                                                      .getTitle();
                                                  if (defaultTargetPlatform ==
                                                          TargetPlatform
                                                              .android ||
                                                      defaultTargetPlatform ==
                                                          TargetPlatform.iOS) {
                                                    await controller
                                                        .printCurrentPage(
                                                      settings:
                                                          PrintJobSettings(
                                                        handledByClient: true,
                                                        jobName: title,
                                                        colorMode:
                                                            PrintJobColorMode
                                                                .COLOR,
                                                        numberOfPages: 1,
                                                      ),
                                                    );
                                                  }
                                                }
                                              : null,
                                          icon: SvgPicture.asset(
                                              'img/print-svgrepo-com (3).svg',
                                              color: hasUrl.value
                                                  ? Colors.black.pt
                                                  : Colors.grey.pt
                                                      .withOpacity(0.4),
                                              height: 27),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              // ── New tab ───────────────────────────────────────
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () async {
                                  final newId = await tabsGETXC.addTab();

                                  setState(() {
                                    achilles.loadURLIFWEBISDEAD.value = '';

                                    achilles.about_blank = true;
                                  });

                                  shieldSettings.getTextController(newId).text =
                                      '';
                                  shieldSettings.userissearching = true;
                                  shieldSettings
                                      .getFocusNode(newId)
                                      .requestFocus();

                                  Navigator.of(context).pop();
                                },
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(9, 7, 0, 7),
                                  child: Row(
                                    children: [
                                      SvgPicture.asset(
                                          'img/square-plus-svgrepo-com.svg',
                                          height: 28,
                                          color: const Color.fromARGB(
                                                  255, 60, 60, 60)
                                              .pt),
                                      const SizedBox(width: 14),
                                      Text(
                                        pas.tabs
                                            ? languageManager
                                                    .translations['newtab'] ??
                                                'New tab'
                                            : languageManager.translations[
                                                    'newtempage'] ??
                                                'New temporary page',
                                        style: TextStyle(
                                            overflow: TextOverflow.ellipsis,
                                            fontSize: 18,
                                            fontFamily: 'OCRF',
                                            color: Color(0xFF1B1B1B).pt),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // ── Downloads ─────────────────────────────────────
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  Navigator.of(ctx).pop();
                                  Navigator.push(
                                    context,
                                    PageRouteBuilder(
                                      pageBuilder: (_, __, ___) => FileStuff(),
                                      transitionDuration: Duration.zero,
                                    ),
                                  );
                                },
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(10, 7, 0, 7),
                                  child: Row(
                                    children: [
                                      SvgPicture.asset(
                                          'img/download-svgrepo-com (4).svg',
                                          height: 24,
                                          color: Colors.black.pt),
                                      const SizedBox(width: 15),
                                      Text(
                                        languageManager
                                                .translations['downloads'] ??
                                            'Downloads',
                                        style: TextStyle(
                                            overflow: TextOverflow.ellipsis,
                                            fontSize: 18,
                                            fontFamily: 'OCRF',
                                            color: Color(0xFF1B1B1B).pt),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // ── Add to homescreen ─────────────────────────────
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () async {
                                  await addshortcuttohomecreen(
                                      context, controller);
                                },
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(9, 7, 0, 7),
                                  child: Row(
                                    children: [
                                      SvgPicture.asset('img/aths.svg',
                                          height: 26,
                                          color: const Color.fromARGB(
                                                  255, 58, 58, 58)
                                              .pt),
                                      const SizedBox(width: 14),
                                      Text(
                                        languageManager.translations['athc'] ??
                                            'Add to homescreen',
                                        style: TextStyle(
                                            overflow: TextOverflow.ellipsis,
                                            fontSize: 18,
                                            fontFamily: 'OCRF',
                                            color: Color(0xFF1B1B1B).pt),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // ── History ───────────────────────────────────────
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  Navigator.of(context).pop();
                                  Navigator.push(
                                    context,
                                    PageRouteBuilder(
                                      pageBuilder: (_, __, ___) => History(),
                                      transitionDuration: Duration.zero,
                                    ),
                                  );
                                },
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(8, 7, 0, 7),
                                  child: Row(
                                    children: [
                                      SvgPicture.asset(
                                          'img/history-svgrepo-comc.svg',
                                          height: 33,
                                          color: const Color(0xFF343434).pt),
                                      const SizedBox(width: 14),
                                      Text(
                                        languageManager
                                                .translations['history'] ??
                                            'History',
                                        style: TextStyle(
                                            overflow: TextOverflow.ellipsis,
                                            fontSize: 18,
                                            fontFamily: 'OCRF',
                                            color: Color(0xFF1B1B1B).pt),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // ── Bookmarks ─────────────────────────────────────
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () async {
                                  if (pas.bookmark == true) {
                                    final currentUrl =
                                        (await controller.getUrl())?.toString();
                                    Navigator.of(context).pop();
                                    Navigator.push(
                                        context,
                                        PageRouteBuilder(
                                            pageBuilder: (_, __, ___) =>
                                                Bookmarkview(
                                                    controller: controller,
                                                    url: currentUrl,
                                                    id: null),
                                            transitionDuration: Duration.zero));
                                  }
                                },
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(10, 7, 0, 7),
                                  child: Row(
                                    children: [
                                      SvgPicture.asset('img/b1.svg',
                                          height: 24,
                                          color: const Color(0xFF343434).pt),
                                      const SizedBox(width: 17),
                                      Text(
                                        languageManager
                                                .translations['bookmarks'] ??
                                            'Bookmarks',
                                        style: TextStyle(
                                            overflow: TextOverflow.ellipsis,
                                            fontSize: 18,
                                            fontFamily: 'OCRF',
                                            color: Color(0xFF1B1B1B).pt),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // ── Desktop mode ──────────────────────────────────

                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () async {
                                  final value = !(achilles.desktop ?? false);
                                  setState(() => achilles.desktop = value);
                                  await achilles
                                      .updatedesktop(value); // save first
                                  await achilles.applyUserScripts(
                                      controller); // scripts match the NEW mode
                                  await achilles.reloadWithCurrentSettings(
                                      controller); // UA changes here
                                  await controller
                                      .reload(); // reload only after that
                                },
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(10, 7, 0, 7),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      SvgPicture.asset(
                                        'img/screen-svgrepo-com.svg',
                                        height: 26,
                                        color: const Color(0xFF343434).pt,
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Text(
                                          languageManager
                                                  .translations['desktop'] ??
                                              'Desktop',
                                          style: TextStyle(
                                            overflow: TextOverflow.ellipsis,
                                            fontSize: 18,
                                            fontFamily: 'OCRF',
                                            color: Color(0xFF1B1B1B).pt,
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(right: 8),
                                        child: SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: Checkbox(
                                            materialTapTargetSize:
                                                MaterialTapTargetSize
                                                    .shrinkWrap,
                                            activeColor:
                                                const Color(0xFFFF4B1F),
                                            checkColor: Colors.white.pt,
                                            fillColor: MaterialStateProperty
                                                .resolveWith(
                                              (states) => states.contains(
                                                      MaterialState.selected)
                                                  ? const Color(0xFFFF4B1F)
                                                  : Colors.white.pt,
                                            ),
                                            side: BorderSide(
                                                color: Color(0xFF888888).pt,
                                                width: 1.2),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(3),
                                            ),
                                            value: achilles.desktop ?? false,
                                            onChanged: (value) async {
                                              final v = value ?? false;
                                              setState(
                                                  () => achilles.desktop = v);
                                              await achilles.updatedesktop(v);
                                              await achilles
                                                  .applyUserScripts(controller);
                                              await achilles
                                                  .reloadWithCurrentSettings(
                                                      controller);
                                              await controller.reload();
                                            },
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // ── Find in page ──────────────────────────────────
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  Navigator.of(context).pop();
                                  shieldSettings.findinpage.value = true;
                                },
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(12, 7, 0, 7),
                                  child: Row(
                                    children: [
                                      SvgPicture.asset(
                                          'img/search-svgrepo-com (1).svg',
                                          height: 24,
                                          color: Colors.black.pt),
                                      const SizedBox(width: 15),
                                      Text(
                                        languageManager.translations['fip'] ??
                                            'Find in page',
                                        style: TextStyle(
                                            overflow: TextOverflow.ellipsis,
                                            fontSize: 18,
                                            fontFamily: 'OCRF',
                                            color: Colors.black.pt),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // ── Load local files ──────────────────────────────
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () async {
                                  Navigator.of(context).pop();

                                  await shieldSettings
                                      .pickAndLoadFile(controller);
                                },
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(12, 7, 0, 7),
                                  child: Row(
                                    children: [
                                      SvgPicture.asset(
                                          'img/check-list-list-svgrepo-com.svg',
                                          height: 24,
                                          color: Colors.black.pt),
                                      const SizedBox(width: 15),
                                      Text(
                                        'Load local files',
                                        style: TextStyle(
                                            overflow: TextOverflow.ellipsis,
                                            fontSize: 18,
                                            fontFamily: 'OCRF',
                                            color: Colors.black.pt),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // ── PAS-AI ────────────────────────────────────────
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => pas_Ai(context, controller),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(12, 7, 0, 7),
                                  child: Row(
                                    children: [
                                      SvgPicture.asset(
                                          'img/ai-ai-svgrepo-com.svg',
                                          height: 20,
                                          color: Colors.black.pt),
                                      const SizedBox(width: 19),
                                      Text(
                                        'PAS-AI',
                                        style: TextStyle(
                                            overflow: TextOverflow.ellipsis,
                                            fontSize: 18,
                                            fontFamily: 'OCRF',
                                            color: Colors.black.pt),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // ── Settings ──────────────────────────────────────
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  Navigator.of(context).pop();
                                  shieldSettings.webViewController = controller;
                                  Navigator.push(
                                    context,
                                    PageRouteBuilder(
                                      pageBuilder: (_, __, ___) => SetPagCont(),
                                      transitionDuration: Duration.zero,
                                    ),
                                  );
                                },
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(10, 7, 0, 7),
                                  child: Row(
                                    children: [
                                      SvgPicture.asset(
                                          'img/settings-svgrepo-com (2).svg',
                                          height: 27,
                                          color: const Color(0xFF292929).pt),
                                      const SizedBox(width: 17),
                                      Text(
                                        languageManager
                                                .translations['settings'] ??
                                            'Settings',
                                        style: TextStyle(
                                            overflow: TextOverflow.ellipsis,
                                            fontSize: 18,
                                            fontFamily: 'OCRF',
                                            color: Colors.black.pt),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // ── Passwords manager ─────────────────────────────
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  Navigator.push(
                                      context,
                                      PageRouteBuilder(
                                          pageBuilder: (_, __, ___) =>
                                              PasswordManagerScreen(),
                                          transitionDuration: Duration.zero));
                                },
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(14, 7, 0, 7),
                                  child: Row(
                                    children: [
                                      SvgPicture.asset(
                                          'img/password-svgrepo-com.svg',
                                          height: 22,
                                          color: const Color(0xFF292929).pt),
                                      const SizedBox(width: 17),
                                      Text(
                                        languageManager
                                                .translations['passger'] ??
                                            'Passwords manager',
                                        style: TextStyle(
                                            overflow: TextOverflow.ellipsis,
                                            fontSize: 18,
                                            fontFamily: 'OCRF',
                                            color: Colors.black.pt),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // ── Close ─────────────────────────────────────────
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => Navigator.of(context).pop(),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(9, 7, 0, 7),
                                  child: Row(
                                    children: [
                                      Transform.rotate(
                                        angle: 55,
                                        child: SvgPicture.asset(
                                            'img/play-svgrepo-com.svg',
                                            height: 30,
                                            color: const Color(0xFF292929).pt),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        languageManager.translations['close'] ??
                                            'Close',
                                        style: TextStyle(
                                            overflow: TextOverflow.ellipsis,
                                            fontSize: 18,
                                            fontFamily: 'OCRF',
                                            color: Colors.black.pt),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        });
      },
    );
  }

  Future<Object?> showSearchEngine(BuildContext context) async {
    loadSettings();
    return await showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel: '',
        barrierColor: Color(0x7E000000),
        transitionDuration: const Duration(milliseconds: 0),
        pageBuilder: (ctx, anim1, anim2) {
          return StatefulBuilder(
            builder: (context, setState) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(9, 0, 9, 0),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Transform.translate(
                      filterQuality: FilterQuality.high,
                      offset: Offset(0, 0),
                      child: Align(
                        alignment: Alignment.center,
                        child: Padding(
                          padding: EdgeInsets.only(
                              top: MediaQuery.of(context).viewPadding.top),
                          child: Container(
                            height: 556,
                            width: double.infinity,
                            padding: const EdgeInsets.fromLTRB(6, 0, 6, 0),
                            decoration: BoxDecoration(
                              color: Colors.white.pt,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  offset: Offset(0, 0),
                                  color:
                                      const Color(0x00FFFFFF).sh.withOpacity(0),
                                  blurRadius: 0,
                                  spreadRadius: 0,
                                ),
                              ],
                            ),
                            child: Center(
                              child: ListView(
                                physics: const BouncingScrollPhysics(),
                                children: [
                                  Center(
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                          0, 0, 0, 22),
                                      child: Transform.translate(
                                        filterQuality: FilterQuality.high,
                                        offset: Offset(0, -6),
                                        child: Text(
                                          languageManager.translations[
                                                  'chosesearchengine'] ??
                                              'Chose search engine',
                                          style: TextStyle(
                                            decoration: TextDecoration.none,
                                            color: Colors.black.pt,
                                            fontSize: 18,
                                            fontFamily: 'OCRF',
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(0, 0, 0, 0),
                                    child: Divider(
                                      color: const Color.fromARGB(
                                              255, 246, 246, 246)
                                          .pt,
                                      height: 1,
                                    ),
                                  ),
                                  Material(
                                    color: Colors
                                        .transparent, // Set the background color (or use transparent)
                                    child: ListTile(
                                      onTap: () async {
                                        shieldSettings.focusNode.requestFocus();
                                        updateSearchEngine(1);
                                        Navigator.of(context).pop();
                                      },
                                      leading: SvgPicture.asset(
                                        height: 24,
                                        'img/google-logo-search-new-svgrepo-com.svg',
                                      ),
                                      trailing: Radio<int>(
                                        activeColor: Color(0xFFB7FF00),
                                        value: 1,
                                        groupValue: selectthisvalue,
                                        onChanged: (value) async {
                                          setState(() {
                                            changiNGsearCHenginES = false;
                                          });
                                          Navigator.of(context).pop();
                                          shieldSettings.focusNode
                                              .requestFocus();
                                          updateSearchEngine(value!);
                                        },
                                      ),
                                      title: Text(
                                        "Google",
                                        style: TextStyle(
                                          color: Colors.black.pt,
                                          fontSize: 18,
                                          fontFamily: 'OCRF',
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(12, 0, 12, 0),
                                    child: Divider(
                                      color: const Color.fromARGB(
                                              255, 244, 244, 244)
                                          .pt,
                                      height: 1,
                                    ),
                                  ),
                                  Material(
                                    color: Colors
                                        .transparent, // Set the background color (or use transparent)
                                    child: ListTile(
                                      onTap: () {
                                        shieldSettings.focusNode.requestFocus();
                                        updateSearchEngine(2);
                                        Navigator.of(context).pop();
                                      },
                                      leading: SvgPicture.asset(
                                        height: 24,
                                        'img/ddg.svg',
                                      ),
                                      trailing: Radio<int>(
                                        activeColor: Color(0xFFB7FF00),
                                        value: 2,
                                        groupValue: selectthisvalue,
                                        onChanged: (value) async {
                                          setState(() {
                                            changiNGsearCHenginES = false;
                                          });
                                          shieldSettings.focusNode
                                              .requestFocus();
                                          updateSearchEngine(value!);
                                          Navigator.of(context).pop();
                                        },
                                      ),
                                      title: Text(
                                        "DuckDuckGo",
                                        style: TextStyle(
                                          fontSize: 18,
                                          color: Colors.black.pt,
                                          fontFamily: 'OCRF',
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(12, 0, 12, 0),
                                    child: Divider(
                                      color: const Color.fromARGB(
                                              255, 244, 244, 244)
                                          .pt,
                                      height: 1,
                                    ),
                                  ),
                                  Material(
                                    color: Colors
                                        .transparent, // Set the background color (or use transparent)
                                    child: ListTile(
                                      onTap: () {
                                        shieldSettings.focusNode.requestFocus();
                                        updateSearchEngine(3);
                                        Navigator.of(context).pop();
                                      },
                                      leading: Container(
                                        width: 27,
                                        height: 27,
                                        decoration: BoxDecoration(
                                          color: const Color(
                                              0x00FFFFFF), // white color
                                          borderRadius:
                                              BorderRadius.circular(0),
                                          image: DecorationImage(
                                            image: AssetImage('img/bing.webp'),
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                      ),
                                      trailing: Radio<int>(
                                        activeColor: Color(0xFFB7FF00),
                                        value: 3,
                                        groupValue: selectthisvalue,
                                        onChanged: (value) async {
                                          setState(() {
                                            changiNGsearCHenginES = false;
                                          });
                                          shieldSettings.focusNode
                                              .requestFocus();
                                          updateSearchEngine(value!);
                                          Navigator.of(context).pop();
                                        },
                                      ),
                                      title: Text(
                                        "Bing",
                                        style: TextStyle(
                                          fontSize: 18,
                                          color: Colors.black.pt,
                                          fontFamily: 'OCRF',
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(12, 0, 12, 0),
                                    child: Divider(
                                      color: const Color.fromARGB(
                                              255, 244, 244, 244)
                                          .pt,
                                      height: 1,
                                    ),
                                  ),
                                  Material(
                                    color: Colors
                                        .transparent, // Set the background color (or use transparent)
                                    child: ListTile(
                                      onTap: () {
                                        shieldSettings.focusNode.requestFocus();
                                        updateSearchEngine(4);
                                        Navigator.of(context).pop();
                                      },
                                      leading: Container(
                                        width: 27,
                                        height: 27,
                                        decoration: BoxDecoration(
                                          color: const Color(
                                              0x00FFFFFF), // white color
                                          borderRadius:
                                              BorderRadius.circular(99),
                                          image: DecorationImage(
                                            image:
                                                AssetImage('img/ecosia.webp'),
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                      ),
                                      trailing: Radio<int>(
                                        activeColor: Color(0xFFB7FF00),
                                        value: 4,
                                        groupValue: selectthisvalue,
                                        onChanged: (value) async {
                                          setState(() {
                                            changiNGsearCHenginES = false;
                                          });
                                          shieldSettings.focusNode
                                              .requestFocus();
                                          updateSearchEngine(value!);
                                          Navigator.of(context).pop();
                                        },
                                      ),
                                      title: Text(
                                        "Ecosia",
                                        style: TextStyle(
                                          fontSize: 18,
                                          color: Colors.black.pt,
                                          fontFamily: 'OCRF',
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(12, 0, 12, 0),
                                    child: Divider(
                                      color: const Color.fromARGB(
                                              255, 244, 244, 244)
                                          .pt,
                                      height: 1,
                                    ),
                                  ),
                                  Material(
                                    color: Colors
                                        .transparent, // Set the background color (or use transparent)
                                    child: ListTile(
                                      onTap: () {
                                        shieldSettings.focusNode.requestFocus();
                                        updateSearchEngine(5);
                                        Navigator.of(context).pop();
                                      },
                                      leading: Container(
                                        width: 27,
                                        height: 27,
                                        decoration: BoxDecoration(
                                          color: const Color(
                                              0x00FFFFFF), // white color
                                          borderRadius:
                                              BorderRadius.circular(99),
                                          image: DecorationImage(
                                            image: AssetImage(
                                                'img/startpage.webp'),
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                      ),
                                      trailing: Radio<int>(
                                        activeColor: Color(0xFFB7FF00),
                                        value: 5,
                                        groupValue: selectthisvalue,
                                        onChanged: (value) async {
                                          setState(() {
                                            changiNGsearCHenginES = false;
                                          });
                                          shieldSettings.focusNode
                                              .requestFocus();
                                          updateSearchEngine(value!);
                                          Navigator.of(context).pop();
                                        },
                                      ),
                                      title: Text(
                                        "Startpage",
                                        style: TextStyle(
                                          fontSize: 18,
                                          color: Colors.black.pt,
                                          fontFamily: 'OCRF',
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(12, 0, 12, 0),
                                    child: Divider(
                                      color: const Color.fromARGB(
                                              255, 244, 244, 244)
                                          .pt,
                                      height: 1,
                                    ),
                                  ),
                                  Material(
                                    color: Colors
                                        .transparent, // Set the background color (or use transparent)
                                    child: ListTile(
                                      onTap: () {
                                        shieldSettings.focusNode.requestFocus();
                                        updateSearchEngine(6);
                                        Navigator.of(context).pop();
                                      },
                                      leading: Container(
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          color: const Color(
                                              0x00FFFFFF), // white color
                                          borderRadius:
                                              BorderRadius.circular(0),
                                          image: DecorationImage(
                                            image: AssetImage('img/qwant.webp'),
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                      ),
                                      trailing: Radio<int>(
                                        activeColor: Color(0xFFB7FF00),
                                        value: 6,
                                        groupValue: selectthisvalue,
                                        onChanged: (value) async {
                                          setState(() {
                                            changiNGsearCHenginES = false;
                                          });
                                          shieldSettings.focusNode
                                              .requestFocus();
                                          updateSearchEngine(value!);
                                          Navigator.of(context).pop();
                                        },
                                      ),
                                      title: Text(
                                        "Qwant",
                                        style: TextStyle(
                                          fontSize: 18,
                                          color: Colors.black.pt,
                                          fontFamily: 'OCRF',
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(12, 0, 12, 0),
                                    child: Divider(
                                      color: const Color.fromARGB(
                                              255, 244, 244, 244)
                                          .pt,
                                      height: 1,
                                    ),
                                  ),
                                  Material(
                                    color: Colors
                                        .transparent, // Set the background color (or use transparent)
                                    child: ListTile(
                                      onTap: () {
                                        shieldSettings.focusNode.requestFocus();
                                        updateSearchEngine(7);
                                        Navigator.of(context).pop();
                                      },
                                      leading: Container(
                                        width: 27,
                                        height: 27,
                                        decoration: BoxDecoration(
                                          color: const Color(
                                              0x00FFFFFF), // white color
                                          borderRadius:
                                              BorderRadius.circular(0),
                                          image: DecorationImage(
                                            image: AssetImage(
                                                'img/bravesearch.webp'),
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                      ),
                                      trailing: Radio<int>(
                                        activeColor: Color(0xFFB7FF00),
                                        value: 7,
                                        groupValue: selectthisvalue,
                                        onChanged: (value) async {
                                          setState(() {
                                            changiNGsearCHenginES = false;
                                          });
                                          shieldSettings.focusNode
                                              .requestFocus();
                                          updateSearchEngine(value!);
                                          Navigator.of(context).pop();
                                        },
                                      ),
                                      title: Text(
                                        "Brave search",
                                        style: TextStyle(
                                          fontSize: 18,
                                          color: Colors.black.pt,
                                          fontFamily: 'OCRF',
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(12, 0, 12, 0),
                                    child: Divider(
                                      color: const Color.fromARGB(
                                              255, 244, 244, 244)
                                          .pt,
                                      height: 1,
                                    ),
                                  ),
                                  Material(
                                    color: Colors
                                        .transparent, // Set the background color (or use transparent)
                                    child: ListTile(
                                      onTap: () {
                                        shieldSettings.focusNode.requestFocus();
                                        updateSearchEngine(8);
                                        Navigator.of(context).pop();
                                      },
                                      leading: Container(
                                        width: 27,
                                        height: 27,
                                        decoration: BoxDecoration(
                                          color: const Color(
                                              0x00FFFFFF), // white color
                                          borderRadius:
                                              BorderRadius.circular(0),
                                          image: DecorationImage(
                                            image: AssetImage('img/mojeek.png'),
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                      ),
                                      trailing: Radio<int>(
                                        activeColor: Color(0xFFB7FF00),
                                        value: 8,
                                        groupValue: selectthisvalue,
                                        onChanged: (value) async {
                                          setState(() {
                                            changiNGsearCHenginES = false;
                                          });
                                          shieldSettings.focusNode
                                              .requestFocus();
                                          updateSearchEngine(value!);
                                          Navigator.of(context).pop();
                                        },
                                      ),
                                      title: Text(
                                        "Mojeek",
                                        style: TextStyle(
                                          fontSize: 18,
                                          color: Colors.black.pt,
                                          fontFamily: 'OCRF',
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        });
  }

  Future<Object?> pas_Ai(BuildContext context, controller) async {
    final List<Map<String, String>> aiList = [
      {'name': 'Claude', 'url': 'https://claude.ai/'},
      {'name': 'Grok', 'url': 'https://grok.com/'},
      {'name': 'Gemini', 'url': 'https://gemini.google.com/'},
      {'name': 'Chat GPT', 'url': 'https://chatgpt.com/'},
      {'name': 'Deepseek', 'url': 'https://chat.deepseek.com/'},
      {'name': 'Qwen', 'url': 'https://chat.qwen.ai/'},
      {'name': 'Venice', 'url': 'https://venice.ai/chat'},
    ];

    return await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: const Color.fromARGB(0, 255, 255, 255),
      transitionDuration: const Duration(milliseconds: 0),
      pageBuilder: (ctx, anim1, anim2) {
        return GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Material(
            color: Colors.transparent,
            child: Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                onTap: () {}, // absorb tap so inner taps don't close dialog
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(9, 106.6, 9, 0),
                  child: Container(
                    width: 207,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color.fromARGB(255, 113, 113, 113).pt,
                        width: 0.2,
                      ),
                      color: const Color.fromARGB(255, 255, 255, 255).pt,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Color.fromARGB(90, 234, 234, 234).sh,
                          offset: Offset(4, 6),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(0, 6, 0, 6),
                      shrinkWrap: true,
                      itemCount: aiList.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        thickness: 0.2,
                        color: Color.fromARGB(255, 200, 200, 200).pt,
                        indent: 16,
                        endIndent: 16,
                      ),
                      itemBuilder: (context, i) {
                        final ai = aiList[i];
                        return GestureDetector(
                          onTap: () {
                            shieldSettings.loadUrl(ai['url']!, controller);
                            Navigator.of(context).pop();
                            Navigator.of(context).pop();
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 11),
                            child: Text(
                              ai['name']!,
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.black.pt,
                                fontFamily: 'OCRF',
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> addshortcuttohomecreenanylink(
      BuildContext context, controller, String url) async {
    final currentUrl = url;
    if (currentUrl == null) {
      Fluttertoast.showToast(msg: "No website loaded");
      return;
    }

// pre-fill title field

    Uint8List? faviconBytes;
    final favicons = await controller.getFavicons();
    if (favicons != null && favicons.isNotEmpty) {
      for (var fav in favicons) {
        if (fav.url != null) {
          try {
            final response = await http.get(Uri.parse(fav.url.toString()));
            if (response.statusCode == 200) {
              faviconBytes = response.bodyBytes;
              break;
            }
          } catch (e) {
            debugPrint("Error fetching favicon: $e");
          }
        }
      }
    }
    if (!context.mounted) return; // <-- add this

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white.pt,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.white.pt,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6.0),
        ),
        title: Text('Change title if you went (optional)',
            style: TextStyle(
              decoration: TextDecoration.none,
              color: Colors.black.pt,
              fontFamily: 'OCRF',
              fontSize: 18,
              fontWeight: FontWeight.w600,
            )),
        content: Row(
          children: [
            if (faviconBytes != null)
              CircleAvatar(
                backgroundColor: const Color.fromARGB(255, 255, 255, 255).pt,
                foregroundColor: Colors.white.pt,
                radius: 12,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                        image: MemoryImage(faviconBytes), fit: BoxFit.contain),
                  ),
                ),
              ),
            SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                  controller: controller,
                  style: TextStyle(
                    decoration: TextDecoration.none,
                    color: Colors.black.pt,
                    fontFamily: 'OCRF',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                  autofocus: true,
                  cursorColor: Colors.blue,
                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.fromLTRB(0, 0, 0, 0),
                    filled: true,
                    fillColor: Color(0xFFFFFFFF).pt,
                    enabledBorder: UnderlineInputBorder(
                        borderRadius: BorderRadius.circular(0),
                        borderSide: const BorderSide(
                            color: Color.fromARGB(255, 71, 133, 255),
                            width: 1.3)),
                    focusedBorder: UnderlineInputBorder(
                      borderRadius: BorderRadius.circular(0),
                      borderSide: const BorderSide(
                          color: Color.fromARGB(255, 71, 133, 255), width: 1.3),
                    ),
                    hintText: languageManager.translations['title'] ?? 'title',
                    hintStyle: TextStyle(
                      overflow: TextOverflow.ellipsis,
                      fontFamily: 'OCRF',
                      wordSpacing: -1,
                      decoration: TextDecoration.none,
                      letterSpacing: -1,
                      fontSize: 18,
                      color: const Color.fromARGB(255, 109, 109, 109).pt,
                      fontWeight: FontWeight.w600,
                    ),
                  )),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel",
                  style: TextStyle(
                    decoration: TextDecoration.none,
                    color: Colors.black.pt,
                    fontFamily: 'OCRF',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ))),
          TextButton(
            onPressed: () async {
              shieldSettings.createShortcut(
                isDynamic: true,
                title: currentUrl,
                url: currentUrl.toString(),
                favicon: faviconBytes,
              );
              Navigator.pop(context);
            },
            child: Text("Create",
                style: TextStyle(
                  decoration: TextDecoration.none,
                  color: Colors.black.pt,
                  fontFamily: 'OCRF',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                )),
          ),
        ],
      ),
    );
  }

  Future<void> addshortcuttohomecreen(BuildContext context, controller) async {
    final currentUrl = await controller.getUrl();
    if (currentUrl == null) {
      Fluttertoast.showToast(msg: "No website loaded");
      return;
    }

    String mainTitle =
        Uri.parse(currentUrl.toString()).host.replaceAll('www.', '');

// pre-fill title field
    final pageTitle = await controller.getTitle();
    shieldSettings.shortcutTitle.text =
        pageTitle?.trim().isNotEmpty == true ? pageTitle!.trim() : mainTitle;
    Uint8List? faviconBytes;
    final favicons = await controller.getFavicons();
    if (favicons != null && favicons.isNotEmpty) {
      for (var fav in favicons) {
        if (fav.url != null) {
          try {
            final response = await http.get(Uri.parse(fav.url.toString()));
            if (response.statusCode == 200) {
              faviconBytes = response.bodyBytes;
              break;
            }
          } catch (e) {
            debugPrint("Error fetching favicon: $e");
          }
        }
      }
    }
    if (!context.mounted) return; // <-- add this

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white.pt,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.white.pt,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6.0),
        ),
        title: Text('Change title if you went (optional)',
            style: TextStyle(
              decoration: TextDecoration.none,
              color: Colors.black.pt,
              fontFamily: 'OCRF',
              fontSize: 18,
              fontWeight: FontWeight.w600,
            )),
        content: Row(
          children: [
            if (faviconBytes != null)
              CircleAvatar(
                backgroundColor: const Color.fromARGB(255, 255, 255, 255).pt,
                foregroundColor: Colors.white.pt,
                radius: 12,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                        image: MemoryImage(faviconBytes), fit: BoxFit.contain),
                  ),
                ),
              ),
            SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                  controller: shieldSettings.shortcutTitle,
                  style: TextStyle(
                    decoration: TextDecoration.none,
                    color: Colors.black.pt,
                    fontFamily: 'OCRF',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                  autofocus: true,
                  cursorColor: Colors.blue,
                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.fromLTRB(0, 0, 0, 0),
                    filled: true,
                    fillColor: Color(0xFFFFFFFF).pt,
                    enabledBorder: UnderlineInputBorder(
                        borderRadius: BorderRadius.circular(0),
                        borderSide: const BorderSide(
                            color: Color.fromARGB(255, 71, 133, 255),
                            width: 1.3)),
                    focusedBorder: UnderlineInputBorder(
                      borderRadius: BorderRadius.circular(0),
                      borderSide: const BorderSide(
                          color: Color.fromARGB(255, 71, 133, 255), width: 1.3),
                    ),
                    hintText: languageManager.translations['title'] ?? 'title',
                    hintStyle: TextStyle(
                      overflow: TextOverflow.ellipsis,
                      fontFamily: 'OCRF',
                      wordSpacing: -1,
                      decoration: TextDecoration.none,
                      letterSpacing: -1,
                      fontSize: 18,
                      color: const Color.fromARGB(255, 109, 109, 109).pt,
                      fontWeight: FontWeight.w600,
                    ),
                  )),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel",
                  style: TextStyle(
                    decoration: TextDecoration.none,
                    color: Colors.black.pt,
                    fontFamily: 'OCRF',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ))),
          TextButton(
            onPressed: () async {
              final pageTitle = await controller.getTitle();

              shieldSettings.createShortcut(
                isDynamic: true,
                title: pageTitle.toString(),
                url: currentUrl.toString(),
                favicon: faviconBytes,
              );
              Navigator.pop(context);
            },
            child: Text("Create",
                style: TextStyle(
                  decoration: TextDecoration.none,
                  color: Colors.black.pt,
                  fontFamily: 'OCRF',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                )),
          ),
        ],
      ),
    );
  }

  buildDangerousDialog(BuildContext context) {
    return StatefulBuilder(builder: (context, setState) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 11, 0, 6),
              child: Transform.translate(
                filterQuality: FilterQuality.high,
                offset: Offset(0, -6),
                child: Text(
                  languageManager.translations['dangtv'] ??
                      'Dangerous to Visit',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    decoration: TextDecoration.none,
                    color: const Color.fromARGB(249, 255, 255, 255).pt,
                    fontWeight: FontWeight.normal,
                    fontSize: 22,
                    letterSpacing: -4,
                    wordSpacing: 4,
                    fontFamily: 'BBQ',
                  ),
                ),
              ),
            ),
          ),
          Text(
            shieldSettings.textEditingController.text,
            style: TextStyle(
              decoration: TextDecoration.none,
              color: const Color.fromARGB(255, 60, 177, 255),
              fontWeight: FontWeight.normal,
              fontSize: 14,
              backgroundColor: Colors.white.pt,
              letterSpacing: 0,
              wordSpacing: 4,
              fontFamily: 'BBQ',
            ),
          ),
          Text(
            languageManager.translations['dsat'] ??
                'Make sure you are visiting trusted domain. This website has been blocked for your security. It is flagged as unsafe and may contain malware, phishing, or harmful content.',
            style: TextStyle(
              decoration: TextDecoration.none,
              color: const Color.fromARGB(255, 255, 255, 255).pt,
              fontWeight: FontWeight.normal,
              fontSize: 19,
              // letterSpacing: -4,
              // wordSpacing: 4,
              fontFamily: 'OCRF',
            ),
          ),
          Text(
            languageManager.translations['recomend'] ?? 'Recommendation:',
            style: TextStyle(
              decoration: TextDecoration.none,
              color: const Color.fromARGB(255, 255, 255, 255).pt,
              fontWeight: FontWeight.normal,
              fontSize: 22,
              letterSpacing: -4,
              wordSpacing: 4,
              fontFamily: 'BBQ',
            ),
          ),
          Text(
            languageManager.translations['dsatreco'] ??
                'Do not visit; ignore and block it. Report the URL to your bank and local cyber-crime/consumer authorities, immediately change passwords, enable MFA on exposed accounts, and monitor (or freeze) your bank/credit activity. If you already submitted information on that website, treat it as a phishing incident and take urgent financial and social-security precautions.',
            style: TextStyle(
              decoration: TextDecoration.none,
              color: const Color.fromARGB(255, 255, 255, 255).pt,
              fontWeight: FontWeight.normal,
              fontSize: 19,
              // letterSpacing: -4,
              // wordSpacing: 4,
              fontFamily: 'OCRF',
            ),
          ),
          Text(
            languageManager.translations['warn'] ??
                'Warning: Proceeding is Unsafe:',
            style: TextStyle(
              decoration: TextDecoration.none,
              color: const Color.fromARGB(255, 255, 255, 255).pt,
              fontWeight: FontWeight.normal,
              fontSize: 22,
              letterSpacing: -4,
              wordSpacing: 4,
              fontFamily: 'BBQ',
            ),
          ),
          Text(
            languageManager.translations['dsatreco'] ??
                'This site is flagged as dangerous. Visiting it may expose you to scams, malware, or identity theft. If you still want to view it only to see what it looks like, you may continue at your own risk.',
            style: TextStyle(
              decoration: TextDecoration.none,
              color: const Color.fromARGB(255, 255, 255, 255).pt,
              fontWeight: FontWeight.normal,
              fontSize: 19,
              // letterSpacing: -4,
              // wordSpacing: 4,
              fontFamily: 'OCRF',
            ),
          ),
          Text(
            shieldSettings.textEditingController.text,
            style: TextStyle(
              decoration: TextDecoration.none,
              color: const Color.fromARGB(255, 60, 177, 255),
              fontWeight: FontWeight.normal,
              fontSize: 14,
              backgroundColor: Colors.white.pt,
              letterSpacing: 0,
              wordSpacing: 4,
              fontFamily: 'BBQ',
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                shieldSettings.continueanyway = true;
              });

              // tooltipController.hideTooltip(immediately: true);
              // shieldSettings.webViewController.loadUrl(
              //   urlRequest: URLRequest(
              //       url: WebUri(shieldSettings.textEditingController.text)),
              // );
            },
            child: Text(
              languageManager.translations['continueanyway'] ??
                  '[ Continue Anyway ]',
              style: TextStyle(
                decoration: TextDecoration.none,
                color: const Color.fromARGB(255, 255, 255, 255).pt,
                fontWeight: FontWeight.normal,
                fontSize: 19,
                // letterSpacing: -4,
                // wordSpacing: 4,
                fontFamily: 'OCRF',
              ),
            ),
          ),
        ],
      );
    });
  }

  Future<void> init() async {}
}
