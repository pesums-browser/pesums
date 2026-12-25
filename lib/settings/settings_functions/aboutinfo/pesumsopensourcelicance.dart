// // ignore_for_file: unnecessary_string_interpolations, unused_element, override_on_non_overriding_member, use_build_context_synchronously

// ignore_for_file: deprecated_member_use

import 'package:pesums/pesums_color.dart';
import 'dart:io';
import 'dart:ui';

import 'package:app_settings/app_settings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_email_sender/flutter_email_sender.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/material.dart';
import 'package:pesums/main_browser_pesums/main_pb_class/pesumsbrowser.dart';

import 'package:pesums/AppLangChangFung/applangchangfund.dart';

// // ignore_for_file: avoid_print, non_constant_identifier_names, avoid_unnecessary_containers, sized_box_for_whitespace
class PesumsBrowser extends InAppBrowser {
  PesumsBrowser(); // ✅ Remove unnecessary parameters

  @override
  Future<void> onBrowserCreated() async {
    print("Browser Created!");
  }

  @override
  Future<void> onLoadStart(url) async {
    print("Started $url");
  }

  @override
  Future<void> onLoadStop(url) async {
    print("Stopped $url");
  }

  @override
  void onProgressChanged(int progress) {
    print("Progress: $progress");
  }

  @override
  void onExit() {
    print("Browser closed!");
  }

  @override
  void onReceivedError(WebResourceRequest request, WebResourceError error) {
    print("Can't load ${request.url}.. Error: ${error.description}");
  }
}

// bool gobackmakepop = false;

// class PesumsOpenSourceLINFO extends StatefulWidget {
//   const PesumsOpenSourceLINFO({super.key});
//   @override
//   State<PesumsOpenSourceLINFO> createState() => _PesumsOpenSourceLINFOState();
// }

// class _PesumsOpenSourceLINFOState extends State<PesumsOpenSourceLINFO> {
//   final PesumsBrowser browser =
//       PesumsBrowser(); // ✅ No need for WebViewEnvironment

//   final settings = InAppBrowserClassSettings(
//     browserSettings: InAppBrowserSettings(
//         hideUrlBar: true,
//         hideToolbarTop: true,
//         hideToolbarBottom: true,
//         hideTitleBar: true,
//         hideDefaultMenuItems: true,
//         hideCloseButton: true,
//         hidden: false,
//         toolbarTopBackgroundColor: Color(0xFFFFFFFF)),
//     webViewSettings: InAppWebViewSettings(
//       disableDefaultErrorPage: true,
//       isInspectable: kReleaseMode,
//     ),
//   );

//   LanguageManager get languageManager => Get.find<LanguageManager>();
//   final email = TextEditingController(text: 'contact.pesums@gmail.com');
//   final nameController = TextEditingController();
//   final feedbackController = TextEditingController();

//   sendEmail(
//       String feedbackController, String body, String recipientemail) async {
//     final Email email = Email(
//       body: body,
//       subject: feedbackController,
//       recipients: [recipientemail],
//       isHTML: false,
//     );
//     await FlutterEmailSender.send(email);
//   }

//   @override
//   void initState() {
//     super.initState();

//     languageManager.loadLanguage();
//   }

//   final links = [
//     "https://raw.githubusercontent.com/pichillilorenzo/flutter_inappwebview/master/LICENSE",
//     "https://raw.githubusercontent.com/flutter/packages/main/packages/url_launcher/url_launcher/LICENSE",
//     "https://raw.githubusercontent.com/fluttercommunity/plus_plugins/main/packages/share_plus/share_plus/LICENSE",
//     "https://raw.githubusercontent.com/crazecoder/open_file/master/LICENSE",
//     "https://raw.githubusercontent.com/tekartik/sqflite/master/sqflite/LICENSE",
//     "https://raw.githubusercontent.com/baseflow/flutter-permission-handler/master/permission_handler/LICENSE",
//     "https://raw.githubusercontent.com/fluttercommunity/plus_plugins/main/packages/device_info_plus/device_info_plus/LICENSE",
//     "https://raw.githubusercontent.com/flutter/packages/main/packages/path_provider/path_provider/LICENSE",
//     "https://raw.githubusercontent.com/cfug/dio/main/LICENSE",
//     "https://raw.githubusercontent.com/spencerccf/app_settings/master/LICENSE",
//     "https://raw.githubusercontent.com/dnfield/flutter_svg/master/LICENSE",
//     "https://raw.githubusercontent.com/flutter/packages/main/packages/shared_preferences/shared_preferences/LICENSE",
//     "https://raw.githubusercontent.com/fluttercommunity/flutter_downloader/master/LICENSE",
//     "https://raw.githubusercontent.com/fluttercommunity/plus_plugins/main/packages/connectivity_plus/connectivity_plus/LICENSE",
//     "https://raw.githubusercontent.com/dart-lang/http/master/LICENSE",
//     "https://raw.githubusercontent.com/dart-lang/path/master/LICENSE",
//     "https://raw.githubusercontent.com/rrousselGit/riverpod/master/LICENSE",
//     "https://raw.githubusercontent.com/jonataslaw/get/master/LICENSE",
//     "https://raw.githubusercontent.com/flutter/packages/main/packages/image_picker/image_picker/LICENSE",
//     "https://raw.githubusercontent.com/flutter/packages/main/packages/local_auth/local_auth/LICENSE",
//     "https://raw.githubusercontent.com/flutter/flutter/master/LICENSE",
//     "https://raw.githubusercontent.com/JetBrains/kotlin-web-site/master/LICENSE",
//     "https://www.apache.org/licenses/LICENSE-2.0",
//     "https://www.mozilla.org/en-US/MPL/2.0/",
//     "https://chromium.googlesource.com/chromium/src/+/main/LICENSE",
//     "https://chromium.googlesource.com/chromium/src/+/refs/heads/main/LICENSE",
//     "https://skia.googlesource.com/skia/+/refs/heads/main/LICENSE",
//     "https://webrtc.googlesource.com/src/+/refs/heads/main/LICENSE",
//     "https://raw.githubusercontent.com/v8/v8/refs/heads/main/LICENSE",
//     "https://raw.githubusercontent.com/JetBrains/kotlin-web-site/master/LICENSE",
//     "https://raw.githubusercontent.com/JetBrains/kotlin/master/license/LICENSE.txt",
//     "https://raw.githubusercontent.com/gradle/gradle/master/LICENSE",
//     "https://raw.githubusercontent.com/apache/commons-io/trunk/LICENSE.txt"
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         backgroundColor: const Color.fromARGB(0, 255, 255, 255),
//         foregroundColor: const Color.fromARGB(0, 255, 255, 255),
//         surfaceTintColor: const Color.fromARGB(0, 255, 255, 255),
//         flexibleSpace: ClipRect(
//           child: BackdropFilter(
//             filter: ImageFilter.blur(
//               sigmaX: 46,
//               sigmaY: 64,
//             ),
//             child: Container(
//               color: Colors.transparent,
//             ),
//           ),
//         ),
//         actions: [],
//         title: Text(
//           languageManager.translations['PesumsOpenSourceLINFO'] ??
//               'Open-source Licances',
//           style: const TextStyle(
//               color: Colors.black, fontFamily: 'OCRF', fontSize: 19),
//         ),
//         automaticallyImplyLeading: false,
//         leading: IconButton(
//           onPressed: () {
//             Navigator.of(context).pop();
//           },
//           icon: SvgPicture.asset(
//             'img/3.svg',
//             height: 22,
//             // ignore: deprecated_member_use
//             color: Colors.black,
//           ),
//         ),
//       ),
//       body: Container(
//         padding: EdgeInsets.fromLTRB(4, 0, 10, 6),
//         child: Center(
//           child: Container(
//               child: ListView.builder(
//             physics: BouncingScrollPhysics(),
//             itemCount: links.length,
//             itemBuilder: (context, index) {
//               return Padding(
//                 padding: const EdgeInsets.fromLTRB(10, 4, 10, 6),
//                 child: GestureDetector(
//                   onTap: () async {
//                     try {
//                       final result = await InternetAddress.lookup('github.com');
//                       if (result.isNotEmpty &&
//                           result[0].rawAddress.isNotEmpty) {
//                         browser.openUrlRequest(
//                           urlRequest: URLRequest(url: WebUri(links[index])),
//                           settings: settings,
//                         );
//                       }
//                     } on SocketException catch (_) {
//                       AppSettings.openAppSettings(
//                           type: AppSettingsType.dataRoaming);
//                     }
//                   },
//                   child: Text(
//                     links[index].replaceAll(
//                         'https://raw.githubusercontent.com/', 'https://'),
//                     style: TextStyle(
//                       height: 1.3,
//                       // decoration: TextDecoration.underline,
//                       fontSize: 9,
//                       overflow: TextOverflow.ellipsis,
//                       fontFamily: 'monospace',
//                       fontWeight: FontWeight.normal,
//                       letterSpacing: -0.2,
//                       color: const Color.fromARGB(255, 33, 118, 255),
//                     ),
//                   ),
//                 ),
//               );
//             },
//           )),
//         ),
//       ),
//     );
//   }

//   _buildDte() {
//     return ScaffoldMessenger.of(context).showSnackBar(SnackBar(
//       padding: EdgeInsets.fromLTRB(0, 0, 0, 60),
//       duration: Duration(seconds: 1),
//       content: Container(
//         padding: EdgeInsets.all(2),
//         decoration: BoxDecoration(
//             color: Color.fromARGB(255, 222, 222, 222),
//             borderRadius: BorderRadius.circular(33)),
//         alignment: Alignment.center,
//         child: GestureDetector(
//           onTap: () {
//             AppSettings.openAppSettings(type: AppSettingsType.wireless);
//           },
//           child: Text(
//             languageManager.translations['connecttointernet'] ??
//                 'Connect to internet',
//             style: TextStyle(
//                 overflow: TextOverflow.ellipsis,
//                 color: Color(0xFF131313),
//                 fontFamily: 'OCRF',
//                 fontSize: 13),
//           ),
//         ),
//       ),
//       width: 188,
//       behavior: SnackBarBehavior.floating,
//       backgroundColor: Color(0x00FFFFFF),
//       elevation: 0,
//     ));
//   }
// }

// class PesumsOpenSourceLINFOView extends StatelessWidget {
//   const PesumsOpenSourceLINFOView({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       backgroundColor: const Color(0xFFFFFFFF),
//       appBar: AppBar(
//         toolbarHeight: 1,
//         shadowColor: Colors.transparent,
//         backgroundColor: const Color(0xFFFFFFFF),
//         foregroundColor: Colors.white,
//         surfaceTintColor: Colors.white,
//         bottomOpacity: 0,
//         toolbarOpacity: 0,
//       ),
//       body: const PesumsOpenSourceLINFO(),
//     );
//   }
// }

// ── License data ──────────────────────────────────────────────────────────────

const _licenses = [
  (
    name: 'flutter_inappwebview',
    author: 'Lorenzo Pichilli',
    license: 'Apache 2.0',
    url:
        'https://github.com/pichillilorenzo/flutter_inappwebview/blob/master/LICENSE',
  ),
  (
    name: 'provider',
    author: 'Remi Rousselet',
    license: 'MIT',
    url: 'https://github.com/rrousselGit/provider/blob/master/LICENSE',
  ),
  (
    name: 'url_launcher',
    author: 'Flutter Authors',
    license: 'BSD 3-Clause',
    url:
        'https://github.com/flutter/packages/blob/main/packages/url_launcher/url_launcher/LICENSE',
  ),
  (
    name: 'share_plus',
    author: 'Flutter Community',
    license: 'BSD 3-Clause',
    url:
        'https://github.com/fluttercommunity/plus_plugins/blob/main/packages/share_plus/share_plus/LICENSE',
  ),
  (
    name: 'open_file',
    author: 'Crazecoder',
    license: 'BSD 2-Clause',
    url: 'https://github.com/crazecoder/open_file/blob/master/LICENSE',
  ),
  (
    name: 'sqflite',
    author: 'Alexandre Roux',
    license: 'MIT',
    url: 'https://github.com/tekartik/sqflite/blob/master/sqflite/LICENSE',
  ),
  (
    name: 'sqflite_sqlcipher',
    author: 'David Martos',
    license: 'MIT',
    url:
        'https://github.com/davidmartos96/sqflite_sqlcipher/blob/master/LICENSE',
  ),
  (
    name: 'permission_handler',
    author: 'Baseflow',
    license: 'MIT',
    url:
        'https://github.com/baseflow/flutter-permission-handler/blob/master/permission_handler/LICENSE',
  ),
  (
    name: 'device_info_plus',
    author: 'Flutter Community',
    license: 'BSD 3-Clause',
    url:
        'https://github.com/fluttercommunity/plus_plugins/blob/main/packages/device_info_plus/device_info_plus/LICENSE',
  ),
  (
    name: 'path_provider',
    author: 'Flutter Authors',
    license: 'BSD 3-Clause',
    url:
        'https://github.com/flutter/packages/blob/main/packages/path_provider/path_provider/LICENSE',
  ),
  (
    name: 'dio',
    author: 'CF-Workers-Queue',
    license: 'MIT',
    url: 'https://github.com/cfug/dio/blob/main/LICENSE',
  ),
  (
    name: 'app_settings',
    author: 'Spencer C',
    license: 'MIT',
    url: 'https://github.com/spencerccf/app_settings/blob/master/LICENSE',
  ),
  (
    name: 'flutter_email_sender',
    author: 'Toni Curti',
    license: 'Apache 2.0',
    url: 'https://github.com/sidlatau/flutter_email_sender/blob/master/LICENSE',
  ),
  (
    name: 'flutter_svg',
    author: 'Dan Field',
    license: 'MIT',
    url: 'https://github.com/dnfield/flutter_svg/blob/master/LICENSE',
  ),
  (
    name: 'shared_preferences',
    author: 'Flutter Authors',
    license: 'BSD 3-Clause',
    url:
        'https://github.com/flutter/packages/blob/main/packages/shared_preferences/shared_preferences/LICENSE',
  ),
  (
    name: 'flutter_downloader',
    author: 'Flutter Community',
    license: 'BSD 3-Clause',
    url:
        'https://github.com/fluttercommunity/flutter_downloader/blob/master/LICENSE',
  ),
  (
    name: 'connectivity_plus',
    author: 'Flutter Community',
    license: 'BSD 3-Clause',
    url:
        'https://github.com/fluttercommunity/plus_plugins/blob/main/packages/connectivity_plus/connectivity_plus/LICENSE',
  ),
  (
    name: 'http',
    author: 'Dart Authors',
    license: 'BSD 3-Clause',
    url: 'https://github.com/dart-lang/http/blob/master/LICENSE',
  ),
  (
    name: 'path',
    author: 'Dart Authors',
    license: 'BSD 3-Clause',
    url: 'https://github.com/dart-lang/path/blob/master/LICENSE',
  ),
  (
    name: 'flutter_riverpod',
    author: 'Remi Rousselet',
    license: 'MIT',
    url: 'https://github.com/rrousselGit/riverpod/blob/master/LICENSE',
  ),
  (
    name: 'get (GetX)',
    author: 'Jonatas Law',
    license: 'MIT',
    url: 'https://github.com/jonataslaw/get/blob/master/LICENSE',
  ),
  (
    name: 'flutter_local_notifications',
    author: 'Michael Bui',
    license: 'BSD 3-Clause',
    url:
        'https://github.com/MaikuB/flutter_local_notifications/blob/master/LICENSE',
  ),
  (
    name: 'app_links',
    author: 'llfbandit',
    license: 'MIT',
    url: 'https://github.com/llfbandit/app_links/blob/master/LICENSE',
  ),
  (
    name: 'image_picker',
    author: 'Flutter Authors',
    license: 'BSD 3-Clause',
    url:
        'https://github.com/flutter/packages/blob/main/packages/image_picker/image_picker/LICENSE',
  ),
  (
    name: 'local_auth',
    author: 'Flutter Authors',
    license: 'BSD 3-Clause',
    url:
        'https://github.com/flutter/packages/blob/main/packages/local_auth/local_auth/LICENSE',
  ),
  (
    name: 'android_intent_plus',
    author: 'Flutter Community',
    license: 'BSD 3-Clause',
    url:
        'https://github.com/fluttercommunity/plus_plugins/blob/main/packages/android_intent_plus/android_intent_plus/LICENSE',
  ),
  (
    name: 'media_store_plus',
    author: 'Karma Nirvana',
    license: 'MIT',
    url: 'https://github.com/karma-nirvana/media_store_plus/blob/main/LICENSE',
  ),
  (
    name: 'fluttertoast',
    author: 'Ponnammal Sivasubramaniam',
    license: 'MIT',
    url: 'https://github.com/ponnamkarthik/FlutterToast/blob/master/LICENSE',
  ),
  (
    name: 'crypto',
    author: 'Dart Authors',
    license: 'BSD 3-Clause',
    url: 'https://github.com/dart-lang/crypto/blob/master/LICENSE',
  ),
  (
    name: 'asn1lib',
    author: 'Jürgen Grabner',
    license: 'MIT',
    url: 'https://github.com/wstrange/asn1lib/blob/master/LICENSE',
  ),
  (
    name: 'just_the_tooltip',
    author: 'Cristian Mclaughlin',
    license: 'MIT',
    url: 'https://github.com/nickmeinhold/just_the_tooltip/blob/master/LICENSE',
  ),
  (
    name: 'async',
    author: 'Dart Authors',
    license: 'BSD 3-Clause',
    url: 'https://github.com/dart-lang/async/blob/master/LICENSE',
  ),
  (
    name: 'synchronized',
    author: 'Alexandre Roux',
    license: 'BSD 2-Clause',
    url: 'https://github.com/tekartik/synchronized.dart/blob/master/LICENSE',
  ),
  (
    name: 'flutter_secure_storage',
    author: 'German Saprykin',
    license: 'BSD 3-Clause',
    url: 'https://github.com/mogol/flutter_secure_storage/blob/develop/LICENSE',
  ),
  (
    name: 'collection',
    author: 'Dart Authors',
    license: 'BSD 3-Clause',
    url: 'https://github.com/dart-lang/collection/blob/master/LICENSE',
  ),
  (
    name: 'file_picker',
    author: 'Miguel Ruivo',
    license: 'MIT',
    url:
        'https://github.com/miguelpruivo/flutter_file_picker/blob/master/LICENSE',
  ),
  (
    name: 'Flutter SDK',
    author: 'Google LLC',
    license: 'BSD 3-Clause',
    url: 'https://github.com/flutter/flutter/blob/master/LICENSE',
  ),
  (
    name: 'Kotlin',
    author: 'JetBrains',
    license: 'Apache 2.0',
    url: 'https://github.com/JetBrains/kotlin/blob/master/license/LICENSE.txt',
  ),
  (
    name: 'Android Open Source Project',
    author: 'Google LLC',
    license: 'Apache 2.0',
    url: 'https://source.android.com/docs/setup/about/licenses',
  ),
  (
    name: 'Chromium',
    author: 'The Chromium Authors',
    license: 'BSD 3-Clause',
    url: 'https://chromium.googlesource.com/chromium/src/+/main/LICENSE',
  ),
];

// ── License badge color ───────────────────────────────────────────────────────

Color _licenseColor(String license) {
  if (license.contains('MIT')) return const Color.fromARGB(255, 174, 218, 73);
  if (license.contains('Apache'))
    return const Color.fromARGB(255, 39, 131, 236);
  if (license.contains('BSD')) return const Color.fromARGB(255, 169, 56, 239);
  if (license.contains('MPL')) return const Color.fromARGB(255, 255, 113, 36);
  return const Color.fromARGB(255, 67, 67, 67).pt;
}

// ── Page ──────────────────────────────────────────────────────────────────────

class PesumsOpenSourceLINFO extends StatefulWidget {
  const PesumsOpenSourceLINFO({super.key});
  @override
  State<PesumsOpenSourceLINFO> createState() => _PesumsOpenSourceLINFOState();
}

class _PesumsOpenSourceLINFOState extends State<PesumsOpenSourceLINFO> {
  final PesumsBrowser browser = PesumsBrowser();

  final _browserSettings = InAppBrowserClassSettings(
    browserSettings: InAppBrowserSettings(
      hideUrlBar: true,
      hideToolbarTop: true,
      hideToolbarBottom: true,
      hideTitleBar: true,
      hideDefaultMenuItems: true,
      hideCloseButton: true,
    ),
    webViewSettings: InAppWebViewSettings(
      disableDefaultErrorPage: true,
      isInspectable: kReleaseMode,
    ),
  );

  LanguageManager get languageManager => Get.find<LanguageManager>();

  Future<void> _openLicense(String url) async {
    try {
      final result = await InternetAddress.lookup('github.com');
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        browser.openUrlRequest(
          urlRequest: URLRequest(url: WebUri(url)),
          settings: _browserSettings,
        );
      }
    } on SocketException {
      if (!mounted) return;
      AppSettings.openAppSettings(type: AppSettingsType.dataRoaming);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white.pt,
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(0, 255, 255, 255).pt,
        foregroundColor: const Color.fromARGB(0, 255, 255, 255).pt,
        surfaceTintColor: const Color.fromARGB(0, 255, 255, 255).pt,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 46, sigmaY: 64),
            child: Container(color: Colors.transparent),
          ),
        ),
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: SvgPicture.asset('img/3.svg', height: 22, color: Colors.black.pt),
        ),
        title: Text(
          languageManager.translations['PesumsOpenSourceLINFO'] ??
              'Open-source Licenses',
          style: TextStyle(
            color: Colors.black.pt,
            fontFamily: 'OCRF',
            fontSize: 19,
            letterSpacing: -1,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(36),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Row(
              children: [
                Text(
                  '${_licenses.length} libraries',
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'OCRF',
                    color: Color(0xFF888888).pt,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(0, 6, 0, 40),
        itemCount: _licenses.length,
        separatorBuilder: (_, __) => Divider(
          height: 1,
          thickness: 0.18,
          color: Color(0xFFE8E8E8).pt,
          indent: 16,
          endIndent: 16,
        ),
        itemBuilder: (context, i) {
          final lib = _licenses[i];
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _openLicense(lib.url),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  // ── index number ─────────────────────────────────────
                  SizedBox(
                    width: 28,
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontSize: 11,
                        fontFamily: 'OCRF',
                        color: Color.fromARGB(255, 173, 173, 173).pt,
                      ),
                    ),
                  ),
                  // ── name + author ────────────────────────────────────
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lib.name,
                          style: TextStyle(
                            fontSize: 15,
                            fontFamily: 'OCRF',
                            color: Color.fromARGB(255, 4, 4, 4).pt,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          lib.author,
                          style: TextStyle(
                            fontSize: 11,
                            fontFamily: 'OCRF',
                            color: Color.fromARGB(255, 133, 133, 133).pt,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // ── license badge ────────────────────────────────────
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: _licenseColor(lib.license).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: _licenseColor(lib.license).withOpacity(0.25),
                        width: 0.5,
                      ),
                    ),
                    child: Text(
                      lib.license,
                      style: TextStyle(
                        fontSize: 10,
                        fontFamily: 'OCRF',
                        color: _licenseColor(lib.license),
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SvgPicture.asset(
                    'img/arrow-back-basic-svgrepo-com.svg',
                    height: 12,
                    color: const Color(0xFFCCCCCC).pt,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Wrapper ───────────────────────────────────────────────────────────────────

class PesumsOpenSourceLINFOView extends StatelessWidget {
  const PesumsOpenSourceLINFOView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF).pt,
      appBar: AppBar(
        toolbarHeight: 1,
        backgroundColor: const Color(0xFFFFFFFF).pt,
        surfaceTintColor: Colors.white.pt,
        elevation: 0,
      ),
      body: const PesumsOpenSourceLINFO(),
    );
  }
}
