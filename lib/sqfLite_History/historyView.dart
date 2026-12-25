// ignore_for_file: deprecated_member_use, avoid_print, unnecessary_brace_in_string_interps, use_build_context_synchronously, unnecessary_string_interpolations

import 'package:pesums/pesums_color.dart';
import 'dart:ui';
import 'package:flutter_inappwebview/flutter_inappwebview.dart'
    as android_webkit;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pesums/main.dart';
import 'package:pesums/main_browser_pesums/logics/logicscodesdb.dart';
import 'package:pesums/sqfLite_History/historyDatabase.dart';
import 'package:pesums/settings/settingpagecontroling.dart';
import 'package:pesums/sqfLite_History/historyModel.dart';
import 'package:pesums/AppLangChangFung/applangchangfund.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final nav = Get.find<NavController>();
  final Historydatabase _myDatabase = Get.find();
  final ShieldSettings shieldSettings = Get.find();
  final LanguageManager languageManager = Get.find();

  bool search = false;
  bool deletecookiebysite = false;
  late TextEditingController historysearchController;

  final _multiPartSuffixes = <String>{
    'co.uk',
    'org.uk',
    'ac.uk',
    'gov.uk',
    'co.jp',
    'co.in',
    'com.au',
    'net.au',
    'org.au',
    'co.nz',
    'co.za',
    'com.br',
    'com.mx',
  };

  String _registrableDomain(String host) {
    final parts = host.split('.');
    if (parts.length <= 2) return host;

    final lastTwo = parts.sublist(parts.length - 2).join('.');
    if (_multiPartSuffixes.contains(lastTwo) && parts.length >= 3) {
      return parts.sublist(parts.length - 3).join('.');
    }
    return lastTwo;
  }

  Future<void> _expireAndVerify(
    CookieManager cookieManager,
    WebUri fullWebUri,
    List<Cookie> cookies,
    String webhosturi,
  ) async {
    for (final cookie in cookies) {
      final path = cookie.path ?? '/';
      final domain = cookie.domain ?? webhosturi;
      final isHostPrefixed = cookie.name.startsWith('__Host-');

      try {
        await cookieManager.setCookie(
          url: fullWebUri,
          name: cookie.name,
          value: 'x',
          domain: isHostPrefixed ? null : domain,
          path: path,
          maxAge: -1,
          isSecure: true,
          isHttpOnly: cookie.isHttpOnly,
        );
      } catch (e) {
        print('XOOXIES setCookie expire failed for "${cookie.name}": $e');
      }
    }

    final distinctDomains = cookies.map((c) => c.domain ?? webhosturi).toSet();
    for (final domain in distinctDomains) {
      await cookieManager.deleteCookies(
          url: fullWebUri, domain: domain, path: '/');
    }
  }

  @override
  void initState() {
    super.initState();
    historysearchController = TextEditingController();
    historysearchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    historysearchController.dispose();
    super.dispose();
  }

  List<Historymodel> _filter(List<Historymodel> items) {
    if (historysearchController.text.isEmpty) return items;
    final query = historysearchController.text.toLowerCase();
    return items
        .where((e) =>
            e.hstryName.toLowerCase().contains(query) ||
            e.hstryUrl.toLowerCase().contains(query))
        .toList();
  }

  void icRp() {
    while (Navigator.canPop(context)) {
      Navigator.of(context).pop();
    }
  }

  Future<void> deleteAllData() async {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: Text(
          languageManager.translations['deleteall'] ?? 'Delete all?',
          style: TextStyle(
            fontSize: 17,
            fontFamily: 'OCRF',
            fontWeight: FontWeight.normal,
            color: Color(0xFF1B1B1B).pt,
          ),
        ),
        content: Text(
          languageManager.translations['daadm'] ??
              'This Will Permanently Delete All Browsing History, All Cookies, All Sites Data.\nThis Action Cannot Be Undone.',
          style: TextStyle(
            fontSize: 16,
            fontFamily: 'OCRF',
            fontWeight: FontWeight.normal,
            color: Color(0xFF1B1B1B).pt,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              languageManager.translations['cancle'] ?? 'Cancel',
              style: TextStyle(
                fontSize: 17,
                fontFamily: 'OCRF',
                fontWeight: FontWeight.normal,
                color: Colors.black.pt,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              shieldSettings.dws();
              await _myDatabase.deleteAll();
              shieldSettings.makenewbornbrowser();
              if (!mounted) return;
              Navigator.of(context).pop();
              Navigator.of(context).pop();
              Fluttertoast.showToast(msg: '100% clean');
              Fluttertoast.showToast(msg: 'Like New Install');
              Fluttertoast.showToast(msg: 'Excluded Pesums Configurations');
            },
            child: Text(
              languageManager.translations['deleteall'] ?? 'Delete all',
              style: const TextStyle(
                fontSize: 17,
                fontFamily: 'OCRF',
                fontWeight: FontWeight.normal,
                color: Color.fromARGB(255, 255, 58, 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> deleteAllSitesData() async {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: Text(
          'Delete Cookies & sites data?',
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'OCRF',
            fontWeight: FontWeight.normal,
            color: Color(0xFF1B1B1B).pt,
          ),
        ),
        content: Text(
          languageManager.translations['dsd'] ??
              'Cookies, logins, site sessions will be PERMANENTLY DELETED. You will be logged out of All sites.',
          style: TextStyle(
            fontSize: 16,
            fontFamily: 'OCRF',
            fontWeight: FontWeight.normal,
            color: Color(0xFF1B1B1B).pt,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              languageManager.translations['cancle'] ?? 'Cancel',
              style: TextStyle(
                fontSize: 17,
                fontFamily: 'OCRF',
                fontWeight: FontWeight.normal,
                color: Colors.black.pt,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              shieldSettings.dws();
              shieldSettings.makenewbornbrowser();
              Fluttertoast.showToast(msg: 'Cookies & Sites Data is Deleted!');
              if (!mounted) return;
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: Text(
              languageManager.translations['deleteall'] ?? 'Delete all',
              style: const TextStyle(
                fontSize: 17,
                fontFamily: 'OCRF',
                fontWeight: FontWeight.normal,
                color: Color.fromARGB(255, 255, 58, 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> deleteAllHistory() async {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: Text(
          'Delete All history?',
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'OCRF',
            fontWeight: FontWeight.normal,
            color: Color(0xFF1B1B1B).pt,
          ),
        ),
        content: Text(
          languageManager.translations['delallhis'] ??
              'All browsing history will be PERMANENTLY DELETED. Cookies, logins & site settings will remain unchanged.',
          style: TextStyle(
            fontSize: 16,
            fontFamily: 'OCRF',
            fontWeight: FontWeight.normal,
            color: Color(0xFF1B1B1B).pt,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              languageManager.translations['cancle'] ?? 'Cancel',
              style: TextStyle(
                fontSize: 17,
                fontFamily: 'OCRF',
                fontWeight: FontWeight.normal,
                color: Colors.black.pt,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              await _myDatabase.deleteAll();
              if (!mounted) return;
              Navigator.of(context).pop();
              Navigator.of(context).pop();
              Navigator.pushReplacement(
                context,
                PageRouteBuilder(
                  pageBuilder: (_, __, ___) => History(),
                  transitionDuration: Duration.zero,
                ),
              );
              Fluttertoast.showToast(msg: 'History Deleted!');
            },
            child: Text(
              languageManager.translations['deleteall'] ?? 'Delete all',
              style: const TextStyle(
                fontSize: 17,
                fontFamily: 'OCRF',
                fontWeight: FontWeight.normal,
                color: Color.fromARGB(255, 255, 58, 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  AppBar _buildSearchAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFFFFFFFF).pt,
      foregroundColor: const Color(0xFFFFFFFF).pt,
      surfaceTintColor: const Color(0xFFFFFFFF).pt,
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
              if (value.contains('. ')) {
                historysearchController.text = value.replaceAll('. ', '.');
              }
            },
            onFieldSubmitted: (value) {
              if (value.startsWith(' ')) {
                historysearchController.text = value.trimLeft();
              }
            },
            style: TextStyle(
              overflow: TextOverflow.ellipsis,
              fontSize: 17,
              fontFamily: 'OCRF',
              color: Color(0xFF212121).pt,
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
            cursorColor: const Color(0xFF1F1F1F).pt,
            controller: historysearchController,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              contentPadding: EdgeInsets.zero,
              filled: true,
              fillColor: const Color(0xFFFFFFFF).pt,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide:
                    BorderSide(color: Color(0xFFFFFFFF).pt, width: 0.2),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide:
                    BorderSide(color: Color(0xFFFFFFFF).pt, width: 0.2),
              ),
              hintText:
                  languageManager.translations['fih'] ?? 'Find in History',
              hintStyle: TextStyle(
                overflow: TextOverflow.ellipsis,
                fontFamily: 'OCRF',
                wordSpacing: -1,
                decoration: TextDecoration.none,
                letterSpacing: -1,
                fontSize: 18,
                color: Color(0xFF6D6D6D).pt,
                fontWeight: FontWeight.w600,
              ),
              prefixIcon: const Padding(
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
      actions: [
        IconButton(
          onPressed: () {
            if (historysearchController.text.isNotEmpty) {
              historysearchController.clear();
            } else {
              setState(() => search = false);
            }
          },
          icon: SvgPicture.asset('img/3.svg', height: 24, color: Colors.black.pt),
        ),
      ],
    );
  }

  AppBar _buildNormalAppBar({required bool isCookieMode}) {
    return AppBar(
      backgroundColor: const Color(0x00FFFFFF).pt,
      foregroundColor: const Color(0x00FFFFFF).pt,
      surfaceTintColor: const Color(0x00FFFFFF).pt,
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 46, sigmaY: 64),
          child: Container(color: const Color(0xD1FFFFFF).pt),
        ),
      ),
      leading: IconButton(
        onPressed: () {
          if (isCookieMode) {
            setState(() => deletecookiebysite = false);
          } else {
            Navigator.of(context).pop();
          }
        },
        icon: SvgPicture.asset(
          'img/arrow-back-basic-svgrepo-com.svg',
          height: 33,
          color: const Color(0xFF1C1C1C).pt,
        ),
      ),
      title: Text(
        isCookieMode
            ? 'Cookies Activity'
            : (languageManager.translations['history'] ?? 'History'),
        style: TextStyle(
          fontWeight: FontWeight.normal,
          color: Color(0xFF414141).pt,
          fontFamily: 'OCRF',
          letterSpacing: -1,
        ),
      ),
      centerTitle: false,
      actions: [
        GestureDetector(
          onTap: () => setState(() => search = true),
          child: SvgPicture.asset(
            'img/search-svgrepo-com (1).svg',
            height: 24,
            color: const Color(0xFF505050).pt,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(11),
          child: GestureDetector(
            onTap: () => mENUMoRVERT(context),
            child: SvgPicture.asset(
              'img/menu-vertical-svgrepo-com.svg',
              height: 24,
              color: const Color(0xFF505050).pt,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppBar appBar;
    if (search) {
      appBar = _buildSearchAppBar();
    } else if (deletecookiebysite) {
      appBar = _buildNormalAppBar(isCookieMode: true);
    } else {
      appBar = _buildNormalAppBar(isCookieMode: false);
    }

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFFFFFFF).pt,
      appBar: appBar,
      body: ValueListenableBuilder<int>(
        valueListenable: _myDatabase.historyNotifier,
        builder: (context, _, __) {
          return FutureBuilder<List<Map<String, Object?>>>(
            future: _myDatabase.getHistoryList(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return Center(
                    child: CircularProgressIndicator(
                  color: Color.fromARGB(255, 238, 238, 238).pt,
                ));
              }
              final all =
                  snapshot.data!.map((e) => Historymodel.toEmp(e)).toList();
              final items = _filter(all);
              if (items.isEmpty) return _buildEmptyState();
              return _buildHistoryList(items);
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            'img/website-history-web-svgrepo-com.svg',
            height: 69,
            color: Colors.grey.pt,
          ),
          const SizedBox(height: 22),
          Text(
            'Pages that you visit appear here',
            style: TextStyle(
              overflow: TextOverflow.ellipsis,
              fontSize: 17,
              fontFamily: 'OCRF',
              fontWeight: FontWeight.normal,
              color: Colors.grey.pt,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Text(
              textAlign: TextAlign.center,
              'Non-private browsing history: Visible here',
              style: TextStyle(
                overflow: TextOverflow.fade,
                fontSize: 16,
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

// Minimal eTLD+1 extraction. Good enough for the common case; doesn't handle
// every entry in the full Public Suffix List (e.g. some obscure ccTLD splits),
// but correctly handles co.uk / com.au / etc. style two-part public suffixes.

//  (tomsmith / SuperSecretPassword!

  Widget _buildHistoryList(List<Historymodel> items) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final revhis = items[index];
        final urlDisplay = () {
          final uri = Uri.tryParse(revhis.hstryUrl);

          if (uri == null) return revhis.hstryUrl;
          final path = uri.path; // /chat/11d4260a-24f3-4c4c-9d8a-c00d41170897
          if (path.isEmpty || path == '/') return uri.host;
          return path;
        }();

        return Container(
          color: const Color(0xFFFFFFFF).pt,
          child: ListTile(
            onLongPress: () {
              Clipboard.setData(ClipboardData(text: revhis.hstryUrl));
              Fluttertoast.showToast(msg: 'Copied ${revhis.hstryUrl}');
            },
            onTap: () {
              Navigator.of(context).pop();
              shieldSettings.loadUrl(
                shieldSettings.textEditingController.text = revhis.hstryUrl,
                shieldSettings.webViewController,
              );
            },
            leading: GestureDetector(
              onLongPress: () {
                Clipboard.setData(ClipboardData(text: revhis.hstryUrl));
                Fluttertoast.showToast(msg: 'Copied ${revhis.hstryUrl}');
              },
              child: CircleAvatar(
                radius: 12,
                backgroundColor: const Color.fromARGB(255, 229, 229, 229).pt,
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Container(
                    width: 27,
                    height: 27,
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 255, 255, 255).pt,
                      borderRadius: BorderRadius.circular(10),
                      image: DecorationImage(
                        image: revhis.favico == null
                            ? const AssetImage('img/gg.png') as ImageProvider
                            : MemoryImage(revhis.favico!),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            title: Text(
              revhis.hstryName.replaceAll('http', '').replaceAll('s://', ''),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.normal,
                fontSize: 16,
                fontFamily: 'OCRF',
                color: Color(0xFF0C0C0C).pt,
                letterSpacing: -1,
              ),
            ),
            subtitle: Text(
              '${revhis.hstryUrl.replaceAll('https://', '')}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.normal,
                fontSize: 14,
                fontFamily: 'OCRF',
                color: Color(0xFF0C0C0C).pt,
                letterSpacing: -1,
              ),
            ),
            trailing: deletecookiebysite
                ? IconButton(
                    color: const Color(0xFFF4F4F4).pt,
                    onPressed: () async {
                      final uri = Uri.parse(revhis.hstryUrl);
                      final webhosturi = uri.host;
                      final fullWebUri = WebUri(uri.toString());
                      final cookieManager = CookieManager.instance();

                      var cookies =
                          await cookieManager.getCookies(url: fullWebUri);

                      if (cookies.isEmpty) {
                        Fluttertoast.showToast(
                            msg:
                                'No cookies to delete at\n${fullWebUri.toString()}');
                        return;
                      }

                      await _expireAndVerify(
                          cookieManager, fullWebUri, cookies, webhosturi);
                      await Future.delayed(const Duration(milliseconds: 500));

                      var remaining =
                          await cookieManager.getCookies(url: fullWebUri);

                      // second pass: if a site's own script re-set something, kill it again
                      if (remaining.isNotEmpty) {
                        await _expireAndVerify(
                            cookieManager, fullWebUri, remaining, webhosturi);
                        await Future.delayed(const Duration(milliseconds: 800));
                        remaining =
                            await cookieManager.getCookies(url: fullWebUri);
                      }

                      if (remaining.isNotEmpty) {
                        final names = remaining.map((c) => c.name).join(', ');
                        Fluttertoast.showToast(
                            msg: 'Site data have been shred excluded: $names');
                        print('XOOXIES AFTER RETRY still present: $names');
                      } else {
                        Fluttertoast.showToast(
                            msg: 'Cookies deleted: $webhosturi');
                        print('XOOXIES AFTER RETRY all gone');
                      }
                      shieldSettings.webViewController?.reload();
                    },
                    icon: SvgPicture.asset(
                      'img/delete-svgrepo-com.svg',
                      height: 24,
                      color: const Color(0xFF444444).pt,
                    ),
                  )
                : IconButton(
                    color: const Color(0xFFF4F4F4).pt,
                    onPressed: () async {
                      await _myDatabase.deleteONE(revhis.id!);
                    },
                    icon: SvgPicture.asset(
                      'img/3.svg',
                      height: 20,
                      color: const Color(0xFF444444).pt,
                    ),
                  ),
          ),
        );
      },
    );
  }

  Future<Object?> mENUMoRVERT(BuildContext context) async {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: const Color(0x00FFFFFF),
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
                    onTap: () {},
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(9, 74, 9, 20),
                      child: Container(
                        width: 288,
                        height: 507,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: const Color(0xFF717171).pt,
                            width: 0.2,
                          ),
                          color: const Color(0xFFFFFFFF).pt,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x5AEAEAEA).sh,
                              offset: Offset(4, 6),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: ListView(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.zero,
                          children: [
                            // Wipes: cookies, site storage/cache, browsing
                            // history, bookmarks & tabs (app DB). Settings
                            // survive. Calls _myDatabase.deleteAll() +
                            // makenewbornbrowser().
                            _menuTile(
                              icon: 'img/delete-svgrepo-com.svg',
                              iconHeight: 21,
                              iconColor: const Color(0xFF505050).pt,
                              label: languageManager
                                      .translations['resetfactory'] ??
                                  'Reset Browser to Factory State',
                              onTap: () => deleteAllData(),
                            ),

                            // Scoped delete: cookies (properly, via
                            // domain/path) for one site. Storage clearing
                            // stays global on Android — see note in build.
                            _menuTile(
                              icon: 'img/check-list-list-svgrepo-com.svg',
                              iconHeight: 26,
                              iconColor: const Color(0xFF4A4A4A).pt,
                              label: languageManager.translations['dcbss'] ??
                                  'Delete Cookies for a Specific Site',
                              onTap: () {
                                Navigator.of(context).pop();
                                setState(() => deletecookiebysite = true);
                              },
                            ),

                            // Wipes: cookies, site storage/cache — ALL
                            // sites. History, bookmarks & tabs survive.
                            // Calls makenewbornbrowser() only.
                            _menuTile(
                              icon: 'img/cookies-svgrepo-comhis.svg',
                              iconHeight: 26,
                              iconColor: const Color(0xFF4A4A4A).pt,
                              label: languageManager
                                      .translations['clearcookiessitedata'] ??
                                  'Clear All Cookies & Site Data',
                              onTap: () => deleteAllSitesData(),
                            ),

                            // Wipes: browsing history only. Cookies,
                            // storage, bookmarks & tabs survive.
                            _menuTile(
                              icon: 'img/history-svgrepo-comc.svg',
                              iconHeight: 29,
                              iconColor: const Color(0xFF343434).pt,
                              label: languageManager
                                      .translations['clearhistoryonly'] ??
                                  'Clear Browsing History Only',
                              onTap: () => deleteAllHistory(),
                            ),

                            _menuTile(
                              icon: 'img/search-svgrepo-com (1).svg',
                              iconHeight: 27,
                              iconColor: const Color(0xFF505050).pt,
                              label: languageManager.translations['fih'] ??
                                  'Find in History',
                              onTap: () {
                                Navigator.of(context).pop();
                                setState(() => search = true);
                              },
                            ),
                            _menuTile(
                              icon: 'img/settings-svgrepo-com (2).svg',
                              iconHeight: 29,
                              iconColor: const Color(0xFF343434).pt,
                              label: languageManager.translations['settings'] ??
                                  'Settings',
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
                            ),
                            _menuTile(
                              icon: 'img/arrow-back-basic-svgrepo-com.svg',
                              iconHeight: 29,
                              iconColor: const Color(0xFF343434).pt,
                              label: languageManager.translations['exit'] ??
                                  'Home',
                              onTap: () {
                                Navigator.of(context).pop();
                                nav.goTo(0);
                              },
                            ),
                            ListTile(
                              contentPadding:
                                  const EdgeInsets.fromLTRB(22, 0, 22, 0),
                              onTap: () => Navigator.of(context).pop(),
                              leading: Transform.rotate(
                                angle: 55,
                                child: SvgPicture.asset(
                                  'img/play-svgrepo-com.svg',
                                  height: 30,
                                  color: const Color(0xFF292929).pt,
                                ),
                              ),
                              title: Text(
                                languageManager.translations['close'] ??
                                    'Close',
                                style: TextStyle(
                                  overflow: TextOverflow.ellipsis,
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

  Widget _menuTile({
    required String icon,
    required double iconHeight,
    required Color iconColor,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.fromLTRB(22, 0, 22, 0),
      onTap: onTap,
      leading: SvgPicture.asset(icon, height: iconHeight, color: iconColor),
      title: Text(
        label,
        style: TextStyle(
          overflow: TextOverflow.clip,
          fontSize: 17,
          fontFamily: 'OCRF',
          fontWeight: FontWeight.normal,
          color: Color(0xFF1B1B1B).pt,
        ),
      ),
    );
  }
}

class History extends StatelessWidget {
  const History({super.key});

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
      body: const HomePage(),
    );
  }
}
