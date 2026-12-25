// ignore_for_file: deprecated_member_use, prefer_const_constructors, non_constant_identifier_names

import 'package:pesums/pesums_color.dart';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:pesums/AppLangChangFung/applangchangfund.dart';
import 'package:pesums/settings/settings_functions/aboutinfo/legalinfo.dart';
import 'package:pesums/settings/settings_functions/aboutinfo/pesumsopensourcelicance.dart';
import 'package:package_info_plus/package_info_plus.dart';

// ── Helpers ───────────────────────────────────────────────────────────────────

Widget _sectionHeader(String label) => Padding(
      padding: const EdgeInsets.fromLTRB(18, 24, 18, 6),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontFamily: 'OCRF',
          color: Color(0xFF999999).pt,
          letterSpacing: 0.8,
        ),
      ),
    );

Widget _divider() => Divider(
      height: 1,
      thickness: 0.18,
      color: Color(0xFFEEEEEE).pt,
      indent: 18,
      endIndent: 18,
    );

Widget _infoRow({
  required String title,
  required String value,
  VoidCallback? onTap,
  VoidCallback? onLongPress,
  bool tappable = false,
}) =>
    GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 13, 16, 13),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'OCRF',
                      letterSpacing: -0.2,
                      color: Color(0xFF111111).pt,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 13,
                      fontFamily: 'OCRF',
                      color: Color(0xFF888888).pt,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            if (tappable)
              SvgPicture.asset(
                'img/right-arrow-svgrepo-com.svg',
                color: const Color(0xFFCCCCCC).pt,
                height: 13,
              ),
          ],
        ),
      ),
    );

// ── Page ──────────────────────────────────────────────────────────────────────

class About extends StatefulWidget {
  const About({super.key});
  @override
  State<About> createState() => _AboutState();
}

class _AboutState extends State<About> {
  LanguageManager get languageManager => Get.find<LanguageManager>();
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  AndroidDeviceInfo? _androidInfo;
  final int currentYear = DateTime.now().year;







String _appVersion = '';

Future<void> _loadVersion() async {
  final info = await PackageInfo.fromPlatform();
  if (!mounted) return;
  setState(() => _appVersion = 'Pesums ${info.version}');
}



  @override
  void initState() {
    super.initState();
    languageManager.loadLanguage();
      _loadVersion();

    _loadDeviceInfo();
  }

  Future<void> _loadDeviceInfo() async {
    try {
      final info = await _deviceInfo.androidInfo;
      if (mounted) setState(() => _androidInfo = info);
    } catch (_) {}
  }

  void _copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    _showCopied();
  }

  void _showCopied() {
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
      width: 72,
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0x00FFFFFF).pt,
      elevation: 0,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final t = languageManager.translations;
    final copyrightYear = currentYear < 2025 ? 2025 : currentYear;

    return Scaffold(
      resizeToAvoidBottomInset: true,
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
          t['aboutpesums'] ?? 'About Pesums',
          style: TextStyle(
            color: Color(0xFF222222).pt,
            fontFamily: 'OCRF',
            fontSize: 20,
            letterSpacing: -0.5,
          ),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          // ── APP ──────────────────────────────────────────────────────────
          _sectionHeader('App'),

       _infoRow(
  title: t['apkversion'] ?? 'Version',
  value: _appVersion,
  onLongPress: () => _copy(_appVersion),
),

          // ── DEVICE ───────────────────────────────────────────────────────
          _sectionHeader('Device'),

          _androidInfo == null
              ? Padding(
                  padding: EdgeInsets.fromLTRB(18, 13, 18, 13),
                  child: Text(
                    'Loading...',
                    style: TextStyle(
                      fontSize: 13,
                      fontFamily: 'OCRF',
                      color: Color(0xFFBBBBBB).pt,
                    ),
                  ),
                )
              : _infoRow(
                  title: t['Device OS'] ?? 'Device OS',
                  value:
                      'Android ${_androidInfo!.version.release}  ·  Build ${_androidInfo!.id}\n${_androidInfo!.manufacturer.toUpperCase()}  ${_androidInfo!.model}',
                  onLongPress: () => _copy(
                      'Android ${_androidInfo!.version.release}; Build/${_androidInfo!.id}'),
                ),

          // ── LEGAL ─────────────────────────────────────────────────────────
          _sectionHeader('Legal'),

          _infoRow(
            title: t['lginfo'] ?? 'Legal information',
            value:
                'Copyright © $copyrightYear Pesums Authors.\nAll rights reserved.',
            tappable: true,
            onTap: () => Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (_, __, ___) => LegalInfo(),
                transitionDuration: Duration.zero,
              ),
            ),
            onLongPress: () => _copy(
                'Copyright © $copyrightYear Pesums Authors. All rights reserved.'),
          ),
          _divider(),
          _infoRow(
            title: 'Open-source licenses',
            value: 'Third-party libraries used in Pesums',
            tappable: true,
            onTap: () => Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (_, __, ___) => PesumsOpenSourceLINFOView(),
                transitionDuration: Duration.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Wrapper ───────────────────────────────────────────────────────────────────

class Jctc5 extends StatelessWidget {
  const Jctc5({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFFFFFFF).pt,
      appBar: AppBar(
        toolbarHeight: 1,
        backgroundColor: const Color(0xFFFFFFFF).pt,
        surfaceTintColor: Colors.white.pt,
        elevation: 0,
      ),
      body: const About(),
    );
  }
}
