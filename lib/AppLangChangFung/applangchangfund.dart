// ignore_for_file: deprecated_member_use, use_build_context_synchronously, library_private_types_in_public_api

import 'package:pesums/pesums_color.dart';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:get/get.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pesums/settings/settingpagecontroling.dart';

bool illc2x = false;

// ── LanguageManager ─────────────────────────────────────────────────
class LanguageManager extends GetxController {
  String _languageCode = 'en';
  Map<String, dynamic> _translations = {};

  String get languageCode => _languageCode;
  Map<String, dynamic> get translations => _translations;

  Future<void> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _languageCode = prefs.getString('languageCode') ?? 'en';
    final jsonString = await DefaultAssetBundle.of(Get.context!)
        .loadString('assets/applangchanger.json');
    _translations = json.decode(jsonString)[_languageCode] ?? {};
    update();
  }

  Future<void> changeLanguage(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('languageCode', languageCode);
    _languageCode = languageCode;
    final jsonString = await DefaultAssetBundle.of(Get.context!)
        .loadString('assets/applangchanger.json');
    _translations = json.decode(jsonString)[_languageCode] ?? {};
    update();
  }
}

// ── Language data model ─────────────────────────────────────────────
class _LangEntry {
  final String code;
  final String title;
  final String subtitle;
  final String flag;

  const _LangEntry({
    required this.code,
    required this.title,
    required this.subtitle,
    required this.flag,
  });
}

const List<_LangEntry> _languages = [
  _LangEntry(
      code: 'en', title: 'English', subtitle: 'English', flag: 'img/gb.svg'),
  _LangEntry(
      code: 'fr', title: 'Français', subtitle: 'Français', flag: 'img/fr.svg'),
  _LangEntry(code: 'ko', title: '한국어', subtitle: 'Korean', flag: 'img/sk.svg'),
  _LangEntry(
      code: 'zh',
      title: 'Zhōngwén',
      subtitle: '中文 (Chinese)',
      flag: 'img/ch.svg'),
  _LangEntry(
      code: 'es', title: 'Español', subtitle: 'Español', flag: 'img/es.svg'),
  _LangEntry(
      code: 'vi',
      title: 'Tiếng Việt',
      subtitle: 'Tiếng Việt',
      flag: 'img/vn.svg'),
  _LangEntry(
      code: 'it', title: 'Italiano', subtitle: 'Italiano', flag: 'img/il.svg'),
  _LangEntry(
      code: 'de',
      title: 'German',
      subtitle: 'Deutsch (German)',
      flag: 'img/gm.svg'),
  _LangEntry(
      code: 'ru',
      title: 'Русский',
      subtitle: 'Русский (Russian)',
      flag: 'img/ru.svg'),
  _LangEntry(
      code: 'ms',
      title: 'Bahasa Melayu',
      subtitle: 'Bahasa Melayu',
      flag: 'img/ma.svg'),
  _LangEntry(
      code: 'uk',
      title: 'українська',
      subtitle: 'Українська (Ukrainian)',
      flag: 'img/uk.svg'),
  _LangEntry(
      code: 'az',
      title: 'Azərbaycan',
      subtitle: 'Azərbaycan (Azerbaijani)',
      flag: 'img/azb.svg'),
  _LangEntry(
      code: 'pt',
      title: 'Português',
      subtitle: 'Português',
      flag: 'img/pb.svg'),
  _LangEntry(
      code: 'pl', title: 'Polski', subtitle: 'Polski', flag: 'img/pl.svg'),
  _LangEntry(
      code: 'da',
      title: 'Nederlands',
      subtitle: 'Nederlands',
      flag: 'img/dm.svg'),
  _LangEntry(
      code: 'sk',
      title: 'Čeština',
      subtitle: 'Čeština (Czech)',
      flag: 'img/czh.svg'),
  _LangEntry(
      code: 'th', title: 'Thai', subtitle: 'ไทย (Thai)', flag: 'img/th.svg'),
  _LangEntry(
      code: 'hu',
      title: 'Magyar',
      subtitle: 'Magyar (Hungarian)',
      flag: 'img/hg.svg'),
  _LangEntry(
      code: 'ro', title: 'Română', subtitle: 'Română', flag: 'img/rm.svg'),
  _LangEntry(
      code: 'id',
      title: 'Bahasa Indonesia',
      subtitle: 'Bahasa Indonesia',
      flag: 'img/idn.svg'),
  _LangEntry(
      code: 'zh-CN',
      title: '中文',
      subtitle: 'Chinese (Simplified)',
      flag: 'img/tw.svg'),
  _LangEntry(
      code: 'ja', title: '日本語', subtitle: '日本語 (Japanese)', flag: 'img/jp.svg'),
  _LangEntry(
      code: 'tr',
      title: 'Türk',
      subtitle: 'Türkçe (Turkish)',
      flag: 'img/tk.svg'),
  _LangEntry(
      code: 'tl',
      title: 'Filipino',
      subtitle: 'Pilipino (Tagalog Filipino)',
      flag: 'img/fp.svg'),
  _LangEntry(
      code: 'am',
      title: 'አማርኛ',
      subtitle: 'አማርኛ (Amharic - Ethiopia)',
      flag: 'img/etp.svg'),
  _LangEntry(
      code: 'el',
      title: 'Ελληνικά',
      subtitle: 'Ελληνικά (Greek)',
      flag: 'img/gk.svg'),
];

// ── LangChangFung widget ────────────────────────────────────────────
class LangChangFung extends StatefulWidget {
  const LangChangFung({super.key});

  @override
  _LangChangFungState createState() => _LangChangFungState();
}

class _LangChangFungState extends State<LangChangFung> {
  final LanguageManager languageManager = Get.find();

  @override
  void initState() {
    super.initState();
    illc2x = true;
  }

  void _selectLanguage(String code) {
    if (languageManager.languageCode == code) return; // already selected

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        contentPadding: const EdgeInsets.fromLTRB(22, 12, 12, 0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6.0)),
        title: Text(
          languageManager.translations['clr'] ?? 'Refresh',
          style: TextStyle(
              color: Colors.black.pt, fontFamily: 'OCRF', fontSize: 17),
        ),
        content: Text(
          languageManager.translations['clrs'] ??
              'Changing Language Required Restart App To Configure Settings',
          style: TextStyle(
              color: Colors.black.pt, fontFamily: 'OCRF', fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await languageManager.changeLanguage(code);
              _restartToSettings();
            },
            child: Text(
              languageManager.translations['cn'] ?? 'Change Now',
              style: const TextStyle(
                  fontFamily: 'OCRF', color: Colors.redAccent, fontSize: 18),
            ),
          ),
        ],
      ),
    );
  }

  void _restartToSettings() {
    while (Navigator.canPop(context)) {
      Navigator.of(context).pop();
    }
    // Navigator.push(
    //   context,
    //   PageRouteBuilder(
    //     pageBuilder: (_, __, ___) => SetPagCont(),
    //     transitionDuration: Duration.zero,
    //   ),
    // );
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => JctcFung(),
        transitionDuration: Duration.zero,
      ),
    );
  }

  WidgetStateProperty<Color> get _radioFill =>
      WidgetStateProperty.resolveWith<Color>((states) {
        if (states.contains(WidgetState.selected)) return Colors.black.pt;
        return Colors.grey.pt;
      });

  WidgetStateProperty<Color> get _radioOverlay =>
      WidgetStateProperty.resolveWith<Color>((states) {
        if (states.contains(WidgetState.hovered)) {
          return Colors.black.withOpacity(0.2);
        }
        return Colors.transparent;
      });

  Widget _buildTile(_LangEntry lang) {
    final isSelected = languageManager.languageCode == lang.code;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          onTap: () => _selectLanguage(lang.code),
          leading: SvgPicture.asset(lang.flag, height: 39),
          title: Text(
            lang.title,
            style: TextStyle(
                color: Colors.black.pt, fontSize: 18, fontFamily: 'OCRF'),
          ),
          subtitle: Text(
            lang.subtitle,
            style: TextStyle(
              color: Color.fromARGB(255, 83, 83, 83).pt,
              fontSize: 16,
              fontFamily: 'OCRF',
            ),
          ),
          trailing: Radio<int>(
            hoverColor: Colors.transparent,
            focusColor: Colors.transparent,
            activeColor: Colors.transparent,
            splashRadius: 24.0,
            overlayColor: _radioOverlay,
            fillColor: _radioFill,
            value: 1,
            groupValue: isSelected ? 1 : 0,
            onChanged: (_) => _selectLanguage(lang.code),
          ),
        ),
        Divider(height: 1, color: Color(0xFFF7F7F7).pt),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LanguageManager>(
      builder: (_) => Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: Colors.white.pt,
        appBar: AppBar(
          backgroundColor: const ui.Color.fromARGB(155, 255, 255, 255).pt,
          surfaceTintColor: Colors.white.pt,
          title: Text(
            languageManager.translations['pl'] ?? 'Pesums Languages',
            style: TextStyle(
                color: Colors.black.pt, fontSize: 21, fontFamily: 'OCRF'),
          ),
          leading: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: SvgPicture.asset(
              'img/3.svg',
              height: 22,
              color: const ui.Color.fromARGB(255, 32, 121, 255),
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 22),
          physics: const BouncingScrollPhysics(),
          children: _languages.map(_buildTile).toList(),
        ),
      ),
    );
  }
}

// ── Shell widget ────────────────────────────────────────────────────
class JctcFung extends StatelessWidget {
  const JctcFung({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFFFFFFF).pt,
      appBar: AppBar(
        toolbarHeight: 1,
        shadowColor: Colors.transparent,
        backgroundColor: const ui.Color.fromARGB(255, 255, 255, 255).pt,
        foregroundColor: Colors.white.pt,
        surfaceTintColor: Colors.white.pt,
        bottomOpacity: 0,
        toolbarOpacity: 0,
      ),
      body: const LangChangFung(),
    );
  }
}
