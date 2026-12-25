// ignore_for_file: non_constant_identifier_names, deprecated_member_use, prefer_const_constructors

import 'package:pesums/pesums_color.dart';
import 'dart:ui';
import 'package:get/get.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter/material.dart';
import 'package:pesums/AppLangChangFung/applangchangfund.dart';
import 'package:pesums/settings/settings_db/settings_db.dart';

// ── Shared switch ─────────────────────────────────────────────────────────────

Widget _pSwitch({required bool value, required ValueChanged<bool> onChanged}) =>
    Switch(
      value: value,
      onChanged: onChanged,
      activeTrackColor: const Color(0xFFFF6123),
      activeColor: Colors.white.pt,
      inactiveTrackColor: const Color(0xFFE8E8E8).pt,
      inactiveThumbColor: Colors.white.pt,
      trackOutlineColor: MaterialStateProperty.all(Colors.transparent),
      trackOutlineWidth: MaterialStateProperty.all(0),
      splashRadius: 0,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );

// ── Section header ────────────────────────────────────────────────────────────

Widget _sectionHeader(String label) => Padding(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 6),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 13,
          fontFamily: 'OCRF',
          color: Color.fromARGB(255, 61, 61, 61).pt,
          letterSpacing: 0.8,
        ),
      ),
    );

// ── Row ───────────────────────────────────────────────────────────────────────

Widget _row({
  required String title,
  required String subtitle,
  required bool value,
  required ValueChanged<bool> onChanged,
  bool danger = false,
}) =>
    GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 12, 12),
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
                      color: danger
                          ? const Color(0xFFCC3300)
                          : const Color(0xFF111111).pt,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      fontFamily: 'OCRF',
                      color: Color(0xFF999999).pt,
                    ),
                  ),
                ],
              ),
            ),
            _pSwitch(value: value, onChanged: onChanged),
          ],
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

// ── Subtitle copy ─────────────────────────────────────────────────────────────
//
// Convention used throughout this screen:
//   ON  = the browser WILL start saving/persisting this data on-device.
//   OFF = nothing new is saved from now on. This is NOT a one-time wipe —
//         toggling off does not delete data that was already stored while
//         the setting was on. Pair each toggle with a "Clear ___" action
//         elsewhere if the user wants existing data erased.

String _historySubtitle(bool enabled) => enabled
    ? 'Every page you visit is saved to your local history'
    : 'Visited pages are not recorded; nothing is added to history';

String _recentSearchSubtitle(bool enabled) => enabled
    ? 'Your search terms are saved so they appear as suggestions later'
    : 'Searches are not saved; no suggestions from past searches';

String _tabsSubtitle(bool enabled) => enabled
    ? 'Open tabs are restored automatically when you reopen the app'
    : 'All tabs close and are lost when the app is closed';

String _bookmarksSubtitle(bool enabled) => enabled
    ? 'You can save pages as bookmarks for quick access later'
    : 'Bookmarking is turned off; the option will not appear';

String _downloadsSubtitle(bool enabled) => enabled
    ? 'Files from the web can be downloaded to your device'
    : 'Downloads are blocked; files cannot be saved to your device';

// ── Page ──────────────────────────────────────────────────────────────────────

class SexrxPrivacyControllsOPT extends StatefulWidget {
  const SexrxPrivacyControllsOPT({super.key});
  @override
  State<SexrxPrivacyControllsOPT> createState() =>
      _SexrxPrivacyControllsOPTState();
}

class _SexrxPrivacyControllsOPTState extends State<SexrxPrivacyControllsOPT> {
  LanguageManager get languageManager => Get.find<LanguageManager>();
  late PAS pas;

  @override
  void initState() {
    super.initState();
    pas = Get.find();
    pas.loadSafe();
    languageManager.loadLanguage();
  }

  void _toggle(VoidCallback body) => setState(body);

  @override
  Widget build(BuildContext context) {
    final t = languageManager.translations;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFFFFFFF).pt,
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
        title: Text(
          t['searchingprivaycontrol'] ?? 'Privacy Controls',
          style: TextStyle(
            fontFamily: 'OCRF',
            color: Color(0xFF222222).pt,
            fontSize: 20,
            letterSpacing: -0.5,
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: SvgPicture.asset('img/3.svg', height: 22, color: Colors.black.pt),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          // ── BROWSING ──────────────────────────────────────────────────────
          _sectionHeader('Browsing'),

          _row(
            title: t['history'] ?? 'History',
            subtitle: _historySubtitle(pas.history),
            value: pas.history,
            onChanged: (v) => _toggle(() {
              pas.history = v;
              pas.updatehistory(v);
            }),
            danger: pas.history,
          ),
          _divider(),
          _row(
            title: t['recentsearch'] ?? 'Recent searches',
            subtitle: _recentSearchSubtitle(pas.recentsearch),
            value: pas.recentsearch,
            onChanged: (v) => _toggle(() {
              pas.recentsearch = v;
              pas.updaterecentsearch(v);
            }),
            danger: pas.recentsearch,
          ),
          _divider(),
          _row(
            title: t['tabs'] ?? 'Tabs',
            subtitle: _tabsSubtitle(pas.tabs),
            value: pas.tabs,
            onChanged: (v) => _toggle(() {
              pas.tabs = v;
              pas.updatetabs(v);
            }),
          ),

          // ── FEATURES ──────────────────────────────────────────────────────
          _sectionHeader('Features'),

          _row(
            title: t['bookmarks'] ?? 'Bookmarks',
            subtitle: _bookmarksSubtitle(pas.bookmark),
            value: pas.bookmark,
            onChanged: (v) => _toggle(() {
              pas.bookmark = v;
              pas.updatebookmark(v);
            }),
          ),
          _divider(),
          _row(
            title: t['downloading'] ?? 'Downloads',
            subtitle: _downloadsSubtitle(pas.downloading),
            value: pas.downloading,
            onChanged: (v) => _toggle(() {
              pas.downloading = v;
              pas.updatedownloading(v);
            }),
          ),
        ],
      ),
    );
  }
}

// ── Wrapper ───────────────────────────────────────────────────────────────────

class SexrxPrivacyControlls extends StatelessWidget {
  SexrxPrivacyControlls({super.key});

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
      body: SexrxPrivacyControllsOPT(),
    );
  }
}
