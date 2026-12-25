// ignore_for_file: deprecated_member_use, use_build_context_synchronously, curly_braces_in_flow_control_structures, collection_methods_unrelated_type
import 'package:pesums/pesums_color.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/src/in_app_webview/in_app_webview_controller.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:pesums/Private_Tabs/privatedatabaseoTabs.dart';
import 'package:pesums/Private_Tabs/privatemodeloTabs.dart';
import 'package:pesums/Tabs/databaseoTabs.dart';
import 'package:pesums/Tabs/modeloTabs.dart' hide Tabsms;
import 'package:pesums/achilles/achilles.dart';

import 'package:pesums/main.dart';
import 'package:pesums/main_browser_pesums/logics/logicscodesdb.dart';
import 'package:pesums/main_browser_pesums/main_pb_class/pesumsbrowser.dart';
import 'package:pesums/sqfLite_History/historyView.dart';
import '../AppLangChangFung/applangchangfund.dart';
import 'package:pesums/settings/settingpagecontroling.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ── Globals (kept — other files may read these) ─────────────────────
bool autoclearcache = true;
dynamic urlfromtab;

class TabsHomePage extends StatefulWidget {
  final String? url;
  const TabsHomePage({super.key, required this.url});
  @override
  State<TabsHomePage> createState() => TabsHomePageState();
}

class TabsHomePageState extends State<TabsHomePage> {
  final nav = Get.find<NavController>();
  TabsmsController tabsGETXC = Get.find<TabsmsController>();
  bool dataisempty = true;

  final Achilles achilles = Get.find();
  final ShieldSettings shieldSettings = Get.find();
  final LanguageManager languageManager = Get.find();

  bool findtabs = false;
  late TextEditingController findtabscontroller;
  // ── SharedPreferences state ────────────────────────────────────────
  Map<String, Object> _prefsData = {};
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // ── SharedPreferences ──────────────────────────────────────────────
  Future<void> _loadAutoClearPref() async {
    final prefs = await SharedPreferences.getInstance();
    final dataString = prefs.getString('data');
    if (mounted) {
      setState(() {
        autoclearcache = prefs.getBool('autoclearcache') ?? true;
        _prefsData = dataString != null
            ? Map<String, Object>.from(jsonDecode(dataString))
            : {};
      });
    }
  }

  Future<void> _saveAutoClearPref() async {
    final prefs = await SharedPreferences.getInstance();
    autoclearcache = !autoclearcache;
    final updateData = {'autoclearcache': autoclearcache};
    if (!mapEquals(_prefsData, updateData)) {
      _prefsData = updateData;
    }
    await prefs.setBool('autoclearcache', autoclearcache);
    await prefs.setString('data', jsonEncode(_prefsData));
  }

  // ── Notifications ──────────────────────────────────────────────────

  // ── Navigation helpers ─────────────────────────────────────────────
  void icRp() {
    while (Navigator.canPop(context)) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _lFnT() async {
    setState(() {
      tabsGETXC.getDataFromDb();
    });
  }

  Future<void> _openNewTab() async {
    final newId = await tabsGETXC.addTab();

    if (!mounted) return;

    setState(() {
      achilles.loadURLIFWEBISDEAD.value = '';
      achilles.about_blank = true;
    });

    shieldSettings.getTextController(newId).text = '';
    shieldSettings.userissearching = true;
    shieldSettings.getFocusNode(newId).requestFocus();

    Navigator.of(context).pop();
  }

  // ── URL display helpers ────────────────────────────────────────────
  String _replaceUrlPrefix(String url) {
    if (url.startsWith('https://www.')) {
      url = url.replaceFirst('https://www.', '');
    } else if (url.startsWith('http://')) {
      url = url.replaceFirst('http://', '');
    } else {
      url = url.replaceFirst('https://', '');
    }
    url = url.replaceAll(RegExp(r'\d+$'), '');
    url = url.replaceAll(RegExp(r'\/$'), '');
    return url;
  }

  String _fullUrlPrefix(String url) {
    if (url.startsWith('New empty tab/')) {
      url = url.replaceAll(RegExp(r'\d+$'), '');
      url = url.replaceAll(RegExp(r'\/$'), '');
    }
    return url;
  }

  Timer? _timer;

  @override
  void initState() {
    super.initState();

    tabsGETXC.getDataFromDb();

    findtabscontroller = TextEditingController();
    _loadAutoClearPref();
    datacheck();
  }

  @override
  void dispose() {
    findtabscontroller.dispose();
    _timer?.cancel(); // stop it when widget is removed

    super.dispose();
  }

  void datacheck() {
    setState(() {
      if (tabsGETXC.pestabs.isNotEmpty) {
        dataisempty = false;
      }
    });
  }

  // ── Snackbar ───────────────────────────────────────────────────────
  void _buildDte() {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 60),
      duration: const Duration(seconds: 2),
      content: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 222, 222, 222).pt,
          borderRadius: BorderRadius.circular(33),
        ),
        alignment: Alignment.center,
        child: Text(
          languageManager.translations['copied'] ?? 'Copied',
          style: TextStyle(
            overflow: TextOverflow.ellipsis,
            color: Color(0xFF131313).pt,
            fontFamily: 'OCRF',
            fontSize: 13,
          ),
        ),
      ),
      width: 68,
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0x00FFFFFF).pt,
      elevation: 0,
    ));
  }

  // ── Build ──────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavController>();
    return WillPopScope(
      onWillPop: () async {
        if (nav.page.value != 0) {
          Navigator.of(context).pop();
          return false;
        }
        return true;
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: const Color.fromARGB(255, 255, 255, 255).pt,
        appBar: findtabs ? _buildSearchAppBar() : _buildMainAppBar(),
        body: Obx(
          () =>
              tabsGETXC.pestabs.isEmpty ? _buildEmptyState() : _buildTabGrid(),
        ),
      ),
    );
  }

  bool rtl = false;

  bool isRTL(String text) {
    if (text.isEmpty) return false;
    final trimmed = text.trimLeft();
    if (trimmed.isEmpty) return false;
    final firstChar = trimmed.characters.first;
    if (RegExp(r'^[0-9\u0660-\u0669\u06F0-\u06F9]$').hasMatch(firstChar))
      return false;
    return RegExp(r'['
            r'\u0600-\u06FF\u0700-\u074F\u0750-\u077F\u0780-\u07BF'
            r'\u07C0-\u07FF\u0840-\u085F\u08A0-\u08FF\uFB1D-\uFB4F'
            r'\uFB50-\uFDFF\uFE70-\uFEFF\u0590-\u05FF'
            r']')
        .hasMatch(firstChar);
  }

  void checkRTL() {
    setState(() {
      rtl = isRTL(findtabscontroller.text);
    });
  }

  // ── AppBar: search mode ────────────────────────────────────────────
  AppBar _buildSearchAppBar() {
    return AppBar(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255).pt,
      foregroundColor: const Color.fromARGB(255, 255, 255, 255).pt,
      surfaceTintColor: const Color.fromARGB(255, 255, 255, 255).pt,
      toolbarHeight: 46,
      toolbarOpacity: 0,
      leadingWidth: double.infinity,
      leading: Container(
        height: 46,
        padding: const EdgeInsets.fromLTRB(6, 9, 46, 7),
        color: const Color(0xFFFFFFFF).pt,
        child: Center(
          child: TextFormField(
            selectionHeightStyle: BoxHeightStyle.strut,
            selectionWidthStyle: BoxWidthStyle.tight,
            onChanged: (value) {
              checkRTL();
              setState(() {});
              if (value.contains('. ')) {
                findtabscontroller.text = value.replaceAll('. ', '.');
              }
            },
            onFieldSubmitted: (value) {
              if (value.startsWith(' ')) {
                findtabscontroller.text = value.trimLeft();
              } else if (value.startsWith(' https')) {
                findtabscontroller.text = value.replaceAll(' ', '');
              }
            },
            textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
            style: TextStyle(
              overflow: TextOverflow.ellipsis,
              fontSize: 17,
              fontFamily: 'OCRF',
              color: Color.fromARGB(255, 33, 33, 33).pt,
              letterSpacing: 0.4,
              decoration: TextDecoration.none,
              shadows: [
                Shadow(
                    blurRadius: 0, offset: Offset(0.1, 0), color: Colors.black.pt),
              ],
              fontWeight: FontWeight.w600,
            ),
            minLines: 1,
            autofocus: true,
            autocorrect: false,
            cursorWidth: 1.8,
            cursorHeight: 27,
            cursorColor: const Color.fromARGB(255, 31, 31, 31).pt,
            controller: findtabscontroller,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              contentPadding: EdgeInsets.zero,
              filled: true,
              fillColor: const Color(0xFFFFFFFF).pt,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: BorderSide(
                  color: Color.fromARGB(255, 255, 255, 255).pt,
                  width: 0.2,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: BorderSide(
                  color: Color.fromARGB(255, 255, 255, 255).pt,
                  width: 0.2,
                ),
              ),
              hintText:
                  languageManager.translations['fot'] ?? 'Find Opened Tabs',
              hintStyle: TextStyle(
                overflow: TextOverflow.ellipsis,
                fontFamily: 'OCRF',
                wordSpacing: -1,
                decoration: TextDecoration.none,
                letterSpacing: -1,
                fontSize: 18,
                color: Color.fromARGB(255, 109, 109, 109).pt,
                fontWeight: FontWeight.w600,
              ),
              prefixIcon: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Padding(
                  padding: EdgeInsets.all(1),
                  child: CircleAvatar(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.transparent,
                    foregroundImage: AssetImage('img/shieldUP.jpg'),
                    radius: 22,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          onPressed: () {
            if (findtabscontroller.text.isNotEmpty) {
              findtabscontroller.clear();
              setState(() {});
            } else {
              setState(() {
                findtabs = false;
              });
            }
          },
          icon: SvgPicture.asset('img/3.svg', height: 24, color: Colors.black.pt),
        ),
      ],
    );
  }

  // ── AppBar: normal mode ────────────────────────────────────────────
  AppBar _buildMainAppBar() {
    return AppBar(
      backgroundColor: const Color.fromARGB(0, 255, 255, 255).pt,
      foregroundColor: const Color.fromARGB(0, 255, 255, 255).pt,
      surfaceTintColor: const Color.fromARGB(0, 255, 255, 255).pt,
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 46, sigmaY: 64),
          child: Container(color: const Color.fromARGB(231, 255, 255, 255).pt),
        ),
      ),
      leading: IconButton(
        onPressed: () {
          Navigator.of(context).pop();
        },
        icon: SvgPicture.asset(
          'img/arrow-back-basic-svgrepo-com.svg',
          height: 33,
          color: Colors.black.pt,
        ),
      ),
      title: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(99)),
        child: Theme(
          data: Theme.of(context).copyWith(
            splashColor: const Color(0x00000000).pt,
            highlightColor: const Color.fromARGB(31, 182, 216, 255),
          ),
          child: ListTile(
            onTap: _openNewTab,
            minLeadingWidth: 0,
            title: Text(
              languageManager.translations['newtab'] ?? 'New Tab',
              style: TextStyle(
                fontWeight: FontWeight.normal,
                color: Color.fromARGB(255, 65, 65, 65).pt,
                fontFamily: 'OCRF',
                fontSize: 21,
                letterSpacing: -1,
              ),
            ),
            trailing: SvgPicture.asset(
              'img/square-plus-svgrepo-com.svg',
              height: 27,
              color: const Color.fromARGB(255, 65, 65, 65).pt,
            ),
          ),
        ),
      ),
      centerTitle: false,
      actions: [
        GestureDetector(
          onTap: () => setState(() {
            findtabs = true;
          }),
          child: SvgPicture.asset(
            'img/search-svgrepo-com (1).svg',
            height: 27,
            color: const Color.fromARGB(255, 66, 66, 66).pt,
          ),
        ),
        IconButton(
          onPressed: () => mENUMoRVERT(context),
          color: const Color.fromARGB(255, 255, 255, 255).pt,
          iconSize: 25,
          tooltip: '',
          icon: SvgPicture.asset(
            'img/menu-vertical-svgrepo-com.svg',
            color: const Color.fromARGB(255, 0, 0, 0).pt,
            height: 25,
          ),
        ),
      ],
    );
  }

  // ── Empty state ────────────────────────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            'img/website-page-web-svgrepo-com.svg',
            height: 69,
            color: Colors.grey.pt,
          ),
          const SizedBox(height: 22),
          Text(
            languageManager.translations['ullfpth'] ??
                "You'll find Pesums tabs here",
            style: TextStyle(
              overflow: TextOverflow.ellipsis,
              fontSize: 18,
              fontFamily: 'OCRF',
              fontWeight: FontWeight.normal,
              color: Colors.grey.pt,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Text(
              textAlign: TextAlign.center,
              languageManager.translations['otvdpst'] ??
                  "Open Tabs to visit different pages at same time",
              style: TextStyle(
                overflow: TextOverflow.fade,
                fontSize: 17,
                fontFamily: 'OCRF',
                fontWeight: FontWeight.normal,
                color: Color(0xFFB6B6B6).pt,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Tab grid ───────────────────────────────────────────────────────
  Widget _buildTabGrid() {
    return RefreshIndicator(
      onRefresh: _lFnT,
      displacement: 40,
      edgeOffset: 4,
      strokeWidth: 1.8,
      backgroundColor: Colors.white.pt,
      color: Colors.red,
      child: Obx(() {
        // <- make it reactive
        // Filter inside Obx so it re-filters when pestabs changes
        final filteredSearches = findtabscontroller.text.isEmpty
            ? List<Tabsms>.from(tabsGETXC.pestabs)
            : tabsGETXC.pestabs
                .where((e) => e.tabsUrl
                    .toString()
                    .toLowerCase()
                    .contains(findtabscontroller.text.toLowerCase()))
                .toList();

        if (tabsGETXC.isLoading.value && filteredSearches.isEmpty) {
          return Center(child: CircularProgressIndicator());
        }

        return GridView.builder(
          physics: const BouncingScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            childAspectRatio: 0.8,
            crossAxisCount: 2,
          ),
          itemCount: filteredSearches.length,
          itemBuilder: (context, index) {
            final revhis = filteredSearches[index];
            return _buildTabCard(revhis);
          },
        );
      }),
    );
  }

  bool anTabIsSelected = false;

// Helper: Compare URLs (from previous code)
  bool _urlsMatch(String url1, String url2) {
    if (url1.isEmpty || url2.isEmpty) return false;

    final normalized1 = _normalizeUrl(url1);
    final normalized2 = _normalizeUrl(url2);

    return normalized1 == normalized2;
  }

// Helper: Normalize URL
  String _normalizeUrl(String url) {
    url = url.trim().replaceAll(RegExp(r'/$'), '');

    if (url.contains('?')) {
      url = url.split('?').first;
    }

    if (url.contains('#')) {
      url = url.split('#').first;
    }

    return url.toLowerCase();
  }

  // ── Single tab card ────────────────────────────────────────────────

  Widget _buildTabCard(Tabsms revhis) {
    return GestureDetector(
      onLongPress: () {
        if (!revhis.tabsUrl.toString().startsWith('New Tab')) {
          Clipboard.setData(
              ClipboardData(text: _fullUrlPrefix(revhis.tabsUrl.toString())));
          Fluttertoast.showToast(msg: 'Copied ${revhis.tabsUrl}');
        }
      },

      onTap: () async {
        final tabId = int.parse(revhis.id.toString());
        achilles.currentUrl.value =
            shieldSettings.getTextController(tabId).text;

        final controller = shieldSettings.getController(revhis.id!);

        if (revhis.tabsUrl.toString().toLowerCase().startsWith('new tab')) {
          achilles.currentUrl.value = revhis.tabsUrl.toString();
          setState(() {
            shieldSettings.userissearching = true;
            shieldSettings.search = false;
          });
          if (controller != null) {
            shieldSettings.loadUrl('', controller);
          }
        } else {
          bool isAlive = false;
          achilles.currentUrl.value = revhis.tabsUrl.toString();

          if (controller != null) {
            try {
              final url = await controller.getUrl();
              if (url == null || url.toString().isEmpty) {
                isAlive = false;
              } else {
                achilles.currentUrl.value = url.toString();
                isAlive = true;
              }
            } catch (_) {
              isAlive = false;
            }
          }

          setState(() {
            shieldSettings.userissearching = !isAlive;
            shieldSettings.search = isAlive;
          });

          if (!isAlive) {
            debugPrint(
                'dead/no controller — arming recovery for tab ${revhis.id}');
            shieldSettings.getTextController(tabId).text =
                revhis.tabsUrl.toString();

            // 🔑 KEY FIX: always arm the recovery value BEFORE switching tabs,
            // so onWebViewCreated has something to load on first build.
            achilles.loadURLIFWEBISDEAD.value = revhis.tabsUrl.toString();

            if (controller != null) {
              // WebView already exists — load directly now.
              shieldSettings.loadUrl('${revhis.tabsUrl}', controller);
            }
            // if controller == null, don't call loadUrl at all — let
            // onWebViewCreated's dead-recovery branch pick up loadURLIFWEBISDEAD.
          }
        }

        shieldSettings.cl.value = revhis.id!;
        if (mounted) Navigator.of(context).pop();
      },

      // onTap: () async {
      //   achilles.currentUrl.value = shieldSettings
      //       .getTextController(
      //         int.parse(revhis.id.toString()),
      //       )
      //       .text;

      //   final controller = shieldSettings.getController(revhis.id!);
      //   if (revhis.tabsUrl.toString().toLowerCase().startsWith('new tab')) {
      //     achilles.currentUrl.value = revhis.tabsUrl.toString();

      //     setState(() {
      //       shieldSettings.userissearching = true;
      //       shieldSettings.search = false;
      //     });

      //    debugPrint(
      //         'revhis.tabsUrl.toString().toLowerCase().startsWith ${revhis.tabsUrl}');

      //     shieldSettings.loadUrl('', controller);
      //   } else {
      //     bool isAlive = false;
      //    debugPrint('new tab url ${revhis.tabsUrl}');
      //     achilles.currentUrl.value = revhis.tabsUrl.toString();

      //     if (controller != null) {
      //       try {
      //         final url = await controller.getUrl();
      //         if (url.toString().isEmpty || url == null) {
      //          debugPrint('ELSE URL $url');
      //           achilles.currentUrl.value = url.toString();

      //           setState(() {
      //             isAlive = false;
      //             shieldSettings.userissearching = true;
      //             shieldSettings.search = false;
      //           });
      //         } else {
      //          debugPrint('ELSE URL $url');
      //           achilles.currentUrl.value = url.toString();
      //           shieldSettings.userissearching = false;
      //           shieldSettings.search = true;
      //           isAlive = true;
      //         }
      //       } catch (_) {
      //         isAlive = false;
      //       }
      //     }

      //    debugPrint('tab ${revhis.id} url ${revhis.tabsUrl} alive? $isAlive');

      //     if (!isAlive) {
      //      debugPrint('dead — clearing stale entries for tab ${revhis.id}');
      //       achilles.currentUrl.value = revhis.tabsUrl.toString();
      //       shieldSettings.userissearching = false;
      //       shieldSettings.search = true;
      //       shieldSettings
      //           .getTextController(
      //             int.parse(revhis.id.toString()),
      //           )
      //           .text = revhis.tabsUrl.toString();
      //       shieldSettings.loadUrl('${revhis.tabsUrl}', controller);
      //     }
      //   }

      //   shieldSettings.cl.value = revhis.id!;
      //   if (mounted) Navigator.of(context).pop();
      // },

      // onTap: () async {
      //   await shieldSettings.getId();

      //   achilles.isswitchtab.value = true;

      //   achilles.clearTABcache = false;
      //   anTabIsSelected = true;
      //   shieldSettings.cl.value = revhis.id!;
      //   achilles.loadURLIFWEBISDEAD.value = revhis.tabsUrl.toString();

      //   // runrn must always equal the tab's id — that's the only key
      //   // onWebViewCreated / setController ever registers controllers under.
      //   shieldSettings.runrn.value = revhis.id!;
      //   achilles.loadedKeys.add(revhis.id!);
      //   achilles.restoreBlockCount(revhis.id!);

      //   final isNewTab = revhis.tabsUrl.toString().startsWith('New Tab/');
      //   final bool isAlive =
      //       achilles.keepAliveMap.containsKey(revhis.id!.toString());

      //   if (isNewTab) {
      //     achilles.callbacks.value = false; // new tab UI, no real load yet
      //     shieldSettings.textEditingController.text = '';
      //     achilles.about_blank = true;
      //     shieldSettings.userissearching = true;
      //     shieldSettings.focusNode.requestFocus();
      //   } else {
      //     if (mounted) {
      //       setState(() {
      //         shieldSettings.focusNode.unfocus();
      //         achilles.about_blank = false;
      //         shieldSettings.userissearching = false;
      //         shieldSettings.textEditingController.text =
      //             revhis.tabsUrl.toString();
      //       });
      //     }

      //     if (!isAlive) {
      //       // dead WebView — this IS a fresh load of an existing tab's URL
      //       achilles.keepAliveMap.remove(revhis.id!.toString());
      //       achilles.loadedKeys.remove(revhis.id!);
      //       achilles.callbacks.value =
      //           false; // reloading = new request, not reuse
      //       achilles.safeReload = true;
      //       achilles.shieldreloadurlworker = revhis.tabsUrl.toString();
      //     } else {
      //       achilles.callbacks.value =
      //           true; // truly reusing a live existing tab
      //     }
      //   }

      //   shieldSettings.search = true;
      //   if (mounted) nav.goTo(0);
      //   setState(() {});
      // },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(13, 10, 13, 10),
        child: Center(
          child: Container(
            color: const Color(0x00FFFFFF).pt,
            child: Stack(
              children: [
                Center(
                  child: Container(
                    height: 300,
                    width: 200,
                    decoration: BoxDecoration(
                      color: Colors.white.pt,
                      border: Border.all(
                        color: shieldSettings.cl.value == revhis.id
                            ? const Color(0xFFFF3613)
                            : const Color.fromARGB(255, 212, 212, 212).pt,
                        width: 0.9,
                      ),
                      borderRadius: const BorderRadius.all(Radius.circular(12)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                              color: revhis.tabsLoadedpage == null &&
                                      shieldSettings.cl.value == revhis.id
                                  ? const Color.fromARGB(255, 255, 78, 29)
                                  : const Color.fromARGB(255, 255, 255, 255).pt,
                              borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(12),
                                  topRight: Radius.circular(12))),
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 14,
                                  backgroundColor:
                                      const Color.fromARGB(255, 255, 255, 255).pt,
                                  child: revhis.favico == null
                                      ? SvgPicture.asset('img/emptyb.svg',
                                          height: 24,
                                          color: const Color.fromARGB(
                                              255, 151, 151, 151).pt)
                                      : Container(
                                          width: 27,
                                          height: 27,
                                          padding: EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: const Color.fromARGB(
                                                255, 255, 255, 255).pt,
                                            borderRadius:
                                                BorderRadius.circular(7),
                                            image: DecorationImage(
                                              image:
                                                  MemoryImage(revhis.favico!),
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                        ),
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    // "ID:${revhis.id}/V${shieldSettings.cl.value}",
                                    _replaceUrlPrefix(
                                        revhis.tabsName.toString()),
                                    style: TextStyle(
                                      fontSize: 17,
                                      color: revhis.favico == null &&
                                              shieldSettings.cl.value ==
                                                  revhis.id
                                          ? const Color.fromARGB(
                                              255, 255, 255, 255).pt
                                          : shieldSettings.cl.value == revhis.id
                                              ? const Color.fromARGB(
                                                  255, 255, 25, 25)
                                              : Color.fromARGB(255, 14, 14, 14).pt,
                                      fontFamily: 'OCRF',
                                      letterSpacing: -1.2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                GestureDetector(
                                  onTap: () async {
                                    if (tabsGETXC.pestabs.length == 1) return;

                                    final deletedTabIndex =
                                        tabsGETXC.pestabs.indexOf(revhis);
                                    final currentlySelectedTabId =
                                        shieldSettings.cl.value;
                                    final deletedTabId = revhis.id;
                                    final deletedTabKey = revhis.tabKey;

                                    if (deletedTabKey != null) {
                                      final controllerToKill = shieldSettings
                                          .getController(deletedTabKey);
                                      final keepAliveToken =
                                          achilles.keepAliveMap[
                                              deletedTabKey.toString()];

                                      if (controllerToKill != null &&
                                          keepAliveToken != null) {
                                        try {
                                          await InAppWebViewController
                                              .disposeKeepAlive(keepAliveToken);
                                          debugPrint(
                                              '✅ disposeKeepAlive succeeded for tabKey $deletedTabKey');
                                        } catch (e, st) {
                                          debugPrint(
                                              '⚠️ disposeKeepAlive failed for tab $deletedTabKey: $e\n$st');
                                        }
                                      } else {
                                        debugPrint(
                                            '⚠️ missing controller or keepAlive token for tabKey $deletedTabKey — cannot force teardown');
                                      }

                                      achilles.loadedKeys.remove(deletedTabKey);
                                      achilles.removeWebKey(deletedTabKey);
                                      shieldSettings
                                          .removeController(deletedTabKey);

                                      debugPrint(
                                          '🗑️ Killed keepAlive + webKey $deletedTabKey for tab $deletedTabId');
                                    }

                                    await tabsGETXC.deleteTab(revhis);
                                    if (!mounted) return;

                                    shieldSettings.maxLength.value =
                                        tabsGETXC.pestabs.length;

                                    // deleted tab was NOT active — just sync cl and done
                                    if (deletedTabId !=
                                        currentlySelectedTabId) {
                                      final currentTab =
                                          tabsGETXC.pestabs.firstWhere(
                                        (t) => t.id == shieldSettings.cl.value,
                                        orElse: () => tabsGETXC.pestabs.first,
                                      );
                                      shieldSettings.cl.value = currentTab.id!;
                                      debugPrint(
                                          '🔑 non-active tab deleted, cl stays at ${currentTab.id}');
                                      return;
                                    }

                                    // deleted tab WAS active — switch to nearest
                                    if (tabsGETXC.pestabs.isEmpty) {
                                      shieldSettings
                                          .textEditingController.text = '';
                                      achilles.about_blank = true;
                                      return;
                                    }

                                    final targetIndex = (deletedTabIndex > 0
                                            ? deletedTabIndex - 1
                                            : 0)
                                        .clamp(0, tabsGETXC.pestabs.length - 1);
                                    final targetTab =
                                        tabsGETXC.pestabs[targetIndex];
                                    shieldSettings.tabCurrentUrls
                                        .remove(targetTab);

                                    shieldSettings.cl.value = targetTab.id!;
                                    PesumsMedia.release(targetTab.id!
                                        as InAppWebViewController);
                                    if (targetTab.tabKey != null &&
                                        targetTab.tabKey != 0) {
                                      // ✅ just restore — permanent living ticket
                                      shieldSettings.cl.value = targetTab.id!;
                                      achilles.loadedKeys.add(targetTab.id!);
                                      achilles.restoreBlockCount(targetTab.id!);
                                      if (targetTab.tabsUrl
                                          .toString()
                                          .startsWith('New Tab/')) {
                                        shieldSettings
                                            .textEditingController.text = '';
                                        achilles.about_blank = true;
                                        shieldSettings.userissearching = true;
                                        shieldSettings.focusNode.requestFocus();
                                      } else {
                                        shieldSettings.focusNode.unfocus();
                                        shieldSettings.search = true;
                                        achilles.about_blank = false;
                                        shieldSettings.userissearching = false;
                                        shieldSettings
                                                .textEditingController.text =
                                            targetTab.tabsUrl.toString();
                                      }
                                    } else {
                                      final targetUrl = RegExp(r'/\d+$')
                                              .hasMatch(
                                                  targetTab.tabsUrl.toString())
                                          ? ""
                                          : targetTab.tabsUrl.toString();
                                      setState(() {
                                        shieldSettings.loadUrl(targetUrl,
                                            shieldSettings.webViewController);
                                      });
                                    }
                                  },
                                  child: CircleAvatar(
                                    radius: 12,
                                    backgroundColor: const Color(0x00005EFF),
                                    child: SvgPicture.asset(
                                      'img/3.svg',
                                      color: revhis.favico == null &&
                                              shieldSettings.cl.value ==
                                                  revhis.id
                                          ? const Color.fromARGB(
                                              255, 255, 255, 255).pt
                                          : shieldSettings.cl.value == revhis.id
                                              ? const Color.fromARGB(
                                                  255, 255, 25, 25)
                                              : Color.fromARGB(255, 14, 14, 14).pt,
                                      height: 27,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Divider(
                          color: shieldSettings.cl.value == revhis.id
                              ? const Color(0xFFFF3613)
                              : Color.fromARGB(255, 186, 186, 186).pt,
                          height: 0.1,
                        ),
                        Expanded(
                          child: revhis.tabsLoadedpage == null
                              ? const SizedBox.shrink()
                              : RepaintBoundary(
                                  child: ClipRRect(
                                    borderRadius: const BorderRadius.vertical(
                                        bottom: Radius.circular(12)),
                                    child: Image.memory(
                                      revhis.tabsLoadedpage!,
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      gaplessPlayback: true,
                                      cacheWidth: 300,
                                    ),
                                  ),
                                ),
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
    );
  }

  // ── Vertical menu dialog ───────────────────────────────────────────
  Future<Object?> mENUMoRVERT(BuildContext context) async {
    return await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: const Color.fromARGB(0, 255, 255, 255),
      transitionDuration: const Duration(milliseconds: 0),
      pageBuilder: (ctx, anim1, anim2) {
        return StatefulBuilder(
          builder: (context, setMenuState) {
            return GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Material(
                color: Colors.transparent,
                child: Align(
                  alignment: Alignment.topRight,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(9, 91, 9, 0),
                      child: Container(
                        width: 288,
                        height: 288,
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
                        child: ListView(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.zero,
                          children: [
                            // Auto clear cache
                            // New tab
                            ListTile(
                              contentPadding:
                                  const EdgeInsets.fromLTRB(22, 0, 22, 0),
                              onTap: () {
                                Navigator.of(context).pop();
                                setState(() {
                                  achilles.callbacks.value == false;
                                });
                                _openNewTab();
                              },
                              leading: SvgPicture.asset(
                                'img/square-plus-svgrepo-com.svg',
                                height: 28,
                                color: const Color.fromARGB(255, 32, 32, 32).pt,
                              ),
                              title: Text(
                                languageManager.translations['onr'] ??
                                    'New tab',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontFamily: 'OCRF',
                                  fontWeight: FontWeight.normal,
                                  color: Color(0xFF1B1B1B).pt,
                                ),
                              ),
                            ),
                            ListTile(
                              contentPadding:
                                  const EdgeInsets.fromLTRB(22, 0, 22, 0),
                              onTap: () {
                                showDialog(
                                  context: context,
                                  barrierDismissible: true,
                                  builder: (context) => AlertDialog(
                                    backgroundColor: const Color(0xFFFFFFFF).pt,
                                    surfaceTintColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      side: BorderSide(
                                        color:
                                            Color.fromARGB(255, 200, 200, 200).pt,
                                        width: 0.2,
                                      ),
                                    ),
                                    titlePadding: const EdgeInsets.fromLTRB(
                                        20, 20, 20, 8),
                                    contentPadding: const EdgeInsets.fromLTRB(
                                        20, 0, 20, 16),
                                    actionsPadding: const EdgeInsets.fromLTRB(
                                        12, 0, 12, 10),
                                    title: Text(
                                      languageManager
                                              .translations['closealltabs'] ??
                                          'Close all tabs?',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontFamily: 'OCRF',
                                        fontWeight: FontWeight.normal,
                                        color: Color(0xFF111111).pt,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                    content: Text(
                                      languageManager.translations[
                                              'desclosealltabs'] ??
                                          'Closed tabs cannot be reopened. You can revisit sites from History.',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontFamily: 'OCRF',
                                        fontWeight: FontWeight.normal,
                                        color: Color(0xFF555555).pt,
                                        height: 1.5,
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(context).pop(),
                                        child: Text(
                                          languageManager
                                                  .translations['cancle'] ??
                                              'Cancel',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontFamily: 'OCRF',
                                            fontWeight: FontWeight.normal,
                                            color: Color(0xFF444444).pt,
                                          ),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () async {
                                          Navigator.pop(context);
                                          Navigator.pop(context);
                                          PesumsMedia.releaseAll();
                                          // Dispose every live keep-alive WebView BEFORE clearing any maps
                                          for (final entry in achilles
                                              .keepAliveMap.entries) {
                                            final tabKeyStr = entry.key;
                                            final keepAliveToken = entry.value;
                                            final tabKey =
                                                int.tryParse(tabKeyStr);
                                            if (tabKey == null) continue;

                                            final controller = shieldSettings
                                                .getController(tabKey);
                                            if (controller != null &&
                                                keepAliveToken != null) {
                                              try {
                                                await InAppWebViewController
                                                    .disposeKeepAlive(
                                                        keepAliveToken);
                                                debugPrint(
                                                    '✅ disposeKeepAlive succeeded for tabKey $tabKey');
                                              } catch (e, st) {
                                                debugPrint(
                                                    '⚠️ disposeKeepAlive failed for tab $tabKey: $e\n$st');
                                              }
                                            } else {
                                              debugPrint(
                                                  '⚠️ missing controller or token for tabKey $tabKey — cannot force teardown');
                                            }
                                          }

                                          achilles.keepAliveMap.clear();
                                          achilles.loadedKeys.clear();
                                          shieldSettings.removeAllControllers();

                                          shieldSettings.tabCurrentUrls.clear();
                                          achilles.resetAllBlockCounts();
                                          await tabsGETXC.deleteAllTabs();
                                          _openNewTab();
                                        },
                                        child: Text(
                                          languageManager.translations[
                                                  'closealltabsdone'] ??
                                              'Close all',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontFamily: 'OCRF',
                                            fontWeight: FontWeight.normal,
                                            color: Color(0xFFE53935),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              leading: SvgPicture.asset(
                                'img/square-minus-svgrepo-com.svg',
                                height: 28,
                                color: const Color.fromARGB(255, 21, 21, 21).pt,
                              ),
                              title: Text(
                                languageManager
                                        .translations['closealltabsdone'] ??
                                    'Close all tabs',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontFamily: 'OCRF',
                                  fontWeight: FontWeight.normal,
                                  color: Color(0xFF1B1B1B).pt,
                                ),
                              ),
                            ),
                            ListTile(
                              contentPadding:
                                  const EdgeInsets.fromLTRB(22, 0, 22, 0),
                              onTap: () {
                                Navigator.of(context).pop();
                                Navigator.push(
                                  context,
                                  PageRouteBuilder(
                                    pageBuilder: (_, __, ___) => SetPagCont(),
                                    transitionDuration: Duration.zero,
                                  ),
                                );
                              },
                              leading: SvgPicture.asset(
                                'img/settings-svgrepo-com (2).svg',
                                height: 29,
                                color: const Color(0xFF343434).pt,
                              ),
                              title: Text(
                                languageManager.translations['settings'] ??
                                    'Settings',
                                style: TextStyle(
                                  overflow: TextOverflow.ellipsis,
                                  fontSize: 17,
                                  fontFamily: 'OCRF',
                                  fontWeight: FontWeight.normal,
                                  color: Color(0xFF1B1B1B).pt,
                                ),
                              ),
                            ),
                            ListTile(
                              contentPadding:
                                  const EdgeInsets.fromLTRB(22, 0, 0, 0),
                              onTap: () async {
                                await _saveAutoClearPref();
                                setMenuState(() {});
                              },
                              leading: Transform.translate(
                                offset: const Offset(-12, 0),
                                child: Theme(
                                  data: Theme.of(context).copyWith(
                                    colorScheme: Theme.of(context)
                                        .colorScheme
                                        .copyWith(
                                            onSurface: const Color.fromARGB(
                                                255, 150, 150, 150).pt),
                                  ),
                                  child: Checkbox(
                                    activeColor:
                                        const Color.fromARGB(255, 255, 66, 33),
                                    checkColor: Colors.white.pt,
                                    fillColor:
                                        WidgetStateProperty.resolveWith<Color>(
                                      (states) =>
                                          states.contains(WidgetState.selected)
                                              ? const Color.fromARGB(
                                                  255, 255, 66, 33)
                                              : Colors.white.pt,
                                    ),
                                    value: autoclearcache,
                                    onChanged: (_) async {
                                      await _saveAutoClearPref();
                                      setMenuState(() {});
                                    },
                                  ),
                                ),
                              ),
                              title: Transform.translate(
                                offset: const Offset(-22, 0),
                                child: Text(
                                  languageManager
                                          .translations['autoclearcache'] ??
                                      'Auto Cache Clear',
                                  style: TextStyle(
                                    overflow: TextOverflow.ellipsis,
                                    fontSize: 17,
                                    letterSpacing: -1,
                                    fontFamily: 'OCRF',
                                    fontWeight: FontWeight.normal,
                                    color: Color(0xFF1B1B1B).pt,
                                  ),
                                ),
                              ),
                            ),
                            // // Close unused tabs
                            // ListTile(
                            //   contentPadding:
                            //       const EdgeInsets.fromLTRB(22, 0, 22, 0),
                            //   onTap: () async {
                            //     await myDatabaseTabsms
                            //         .deleteTabsWithUrlEndingWithNumbers();
                            //     Navigator.of(context).pop();
                            //   },
                            //   leading: SvgPicture.asset(
                            //     'img/file-denied-svgrepo-com.svg',
                            //     height: 29,
                            //   ),
                            //   title: Text(
                            //     languageManager.translations['closeallut'] ??
                            //         'Close unused tabs',
                            //     style: const TextStyle(
                            //       fontSize: 17,
                            //       fontFamily: 'OCRF',
                            //       fontWeight: FontWeight.normal,
                            //       color: Color(0xFF1B1B1B),
                            //     ),
                            //   ),
                            // ),
                            // Find tabs

                            ListTile(
                              contentPadding:
                                  const EdgeInsets.fromLTRB(22, 0, 22, 0),
                              onTap: () {
                                Navigator.of(context).pop();
                                setState(() {
                                  findtabs = true;
                                });
                              },
                              leading: SvgPicture.asset(
                                'img/search-svgrepo-com (1).svg',
                                height: 27,
                                color: const Color.fromARGB(255, 66, 66, 66).pt,
                              ),
                              title: Text(
                                languageManager.translations['fot'] ??
                                    'Find Opened Tabs',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontFamily: 'OCRF',
                                  fontWeight: FontWeight.normal,
                                  color: Color(0xFF1B1B1B).pt,
                                ),
                              ),
                            ),

                            ListTile(
                              contentPadding:
                                  const EdgeInsets.fromLTRB(22, 0, 22, 0),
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
                              leading: SvgPicture.asset(
                                'img/history-svgrepo-comc.svg',
                                height: 27,
                                color: const Color.fromARGB(255, 66, 66, 66).pt,
                              ),
                              title: Text(
                                languageManager.translations['history'] ??
                                    'History',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontFamily: 'OCRF',
                                  fontWeight: FontWeight.normal,
                                  color: Color(0xFF1B1B1B).pt,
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
            );
          },
        );
      },
    );
  }
}

// ── Shell widget ────────────────────────────────────────────────────
class Tabs extends StatelessWidget {
  final String? url;
  const Tabs({super.key, required this.url});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFFFFFFF).pt,
      appBar: AppBar(
        toolbarHeight: 1,
        shadowColor: Colors.transparent,
        backgroundColor: const Color(0xFFFFFFFF).pt,
        foregroundColor: Colors.white.pt,
        surfaceTintColor: Colors.white.pt,
        bottomOpacity: 0,
        toolbarOpacity: 0,
      ),
      body: TabsHomePage(url: url),
    );
  }
}
