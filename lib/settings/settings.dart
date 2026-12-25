// ignore_for_file: deprecated_member_use, prefer_const_constructors, non_constant_identifier_names, await_only_futures

import 'package:pesums/pesums_color.dart';
import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:pesums/Tabs/support.dart';

import 'package:pesums/main.dart';
import 'package:pesums/settings/settings_functions/animated_story.dart';
import 'package:pesums/settings/settings_functions/readme.dart';
import 'package:pesums/settings/settings_functions/searxcontrols.dart';
import 'package:share_plus/share_plus.dart';
import 'settings_functions/about.dart';
import 'settings_functions/language.dart';
import 'settings_functions/downloads.dart';
import 'settings_functions/e_mail_fb.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'settings_functions/notification.dart';
import 'package:app_settings/app_settings.dart';
import 'package:pesums/password_manager/password_manager.dart';
import 'package:pesums/AppLangChangFung/applangchangfund.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pesums/settings/settings_functions/sitesettings.dart';

// ── Helpers ───────────────────────────────────────────────────────────────────
// ── Helpers (card style) ──────────────────────────────────────────────────────
const double _kOuter = 24; // round corner of a card
const double _kInner = 6; // small corner between rows of the same card

Widget _sectionHeader(String label) => Padding(
      padding: const EdgeInsets.fromLTRB(26, 22, 18, 8),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontFamily: 'OCRF',
          color: Color.fromARGB(255, 98, 98, 98).pt,
          letterSpacing: 0.8,
        ),
      ),
    );

class _Row {
  final String icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool destructive;
  final bool showArrow;
  final Color? iconColor;
  const _Row({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.destructive = false,
    this.showArrow = true,
    this.iconColor,
  });
}

// One category = one card. Pass its rows in order, corners are handled for you.
Widget _group(List<_Row> rows) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: List.generate(rows.length, (i) {
          final first = i == 0;
          final last = i == rows.length - 1;
          final r = rows[i];
          final radius = BorderRadius.vertical(
            top: Radius.circular(first ? _kOuter : _kInner),
            bottom: Radius.circular(last ? _kOuter : _kInner),
          );
          return Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 2),
            child: Material(
              color: Colors.white.pt,
              borderRadius: radius,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: r.onTap,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F2F2).pt,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: SvgPicture.asset(
                          r.icon,
                          height: 26,
                          color: r.iconColor ??
                              const Color.fromARGB(255, 58, 58, 58).pt,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              r.title,
                              style: TextStyle(
                                fontSize: 17,
                                fontFamily: 'OCRF',
                                letterSpacing: -0.2,
                                color: r.destructive
                                    ? const Color(0xFFCC3300)
                                    : const Color(0xFF111111).pt,
                              ),
                            ),
                            if (r.subtitle != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                r.subtitle!,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontFamily: 'OCRF',
                                  color: Color.fromARGB(255, 109, 109, 109).pt,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (r.showArrow)
                        SvgPicture.asset(
                          'img/right-arrow-svgrepo-com.svg',
                          color: const Color(0xFFCCCCCC).pt,
                          height: 13,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
// ── Page ──────────────────────────────────────────────────────────────────────

class Settings extends StatefulWidget {
  const Settings({super.key});
  @override
  State<Settings> createState() => SettingsState();
}

class SettingsState extends State<Settings> {
  LanguageManager get languageManager => Get.find<LanguageManager>();

  @override
  void initState() {
    super.initState();
    languageManager.loadLanguage();
  }

  void _go(Widget page) => Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => page,
          transitionDuration: Duration.zero,
        ),
      );

  void icRp() {
    while (Navigator.canPop(context)) {
      Navigator.of(context).pop();
    }
  }

  final nav = Get.find<NavController>();

  @override
  Widget build(BuildContext context) {
    final t = languageManager.translations;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color.fromARGB(255, 248, 248, 248).pt,
      body: GestureDetector(
        onHorizontalDragUpdate: (d) {
          if (d.delta.dx > 0) Navigator.of(context).pop();
        },
        child: SafeArea(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 12),
            children: [
              _sectionHeader(t['general'] ?? 'General'),
              _group([
                _Row(
                  icon: 'img/xDown.svg', // ← replace svg name
                  title: t['downloads activity'] ?? 'Downloads',
                  subtitle: 'Downloaded files path',
                  onTap: () => _go(Jctc2()),
                ),
                _Row(
                  icon: 'img/color-plate-svgrepo-com.svg',
                  title: t['Theme'] ?? 'Theme',
                  subtitle: t['themehint'] ??
                      'Follow system, light, dark or AMOLED black',
                  onTap: () => showPesumsThemePicker(context),
                ),
                _Row(
                  icon: 'img/wifi-high-thin-svgrepo-com.svg', // ← replace
                  title: t['wireless & network'] ?? 'Wireless & Network',
                  subtitle: 'System network settings',
                  onTap: () => AppSettings.openAppSettings(
                      type: AppSettingsType.wireless),
                ),
              ]),
              _sectionHeader(t['network & privacy'] ?? 'Privacy & Security'),
              _group([
                _Row(
                  icon: 'img/options-svgrepo-com (2).svg', // ← replace
                  title: t['sitesetting'] ?? 'Site Settings',
                  subtitle:
                      'Camera, Cookies, Location, JS, WebRTC, Fingerprinting, Ad-tracekrs',
                  onTap: () => _go(SitSet()),
                ),
                _Row(
                  icon: 'img/private-network-01-svgrepo-com.svg', // ← replace
                  title: t['searchingprivaycontrol'] ?? 'Privacy Controls',
                  subtitle: 'History, tabs, bookmarks, search',
                  onTap: () => _go(SexrxPrivacyControlls()),
                ),
              ]),
              _sectionHeader(t['securityandsearch'] ?? 'Security'),
              _group([
                _Row(
                  icon: 'img/key-5-svgrepo-com.svg', // ← replace
                  title: t['passger'] ?? 'Passwords Manager',
                  subtitle: 'Stored credentials',
                  onTap: () => _go(PasswordManagerScreen()),
                ),
              ]),
              _sectionHeader(t['info'] ?? 'About'),
              _group([
                _Row(
                  icon: 'img/alert-svgrepo-com.svg', // ← replace
                  title: t['aboutpesums'] ?? 'About Pesums',
                  subtitle: 'Version, licenses, open source',
                  onTap: () => _go(Jctc5()),
                ),
                _Row(
                  icon: 'img/shadowsocks-svgrepo-com.svg', // ← replace
                  title: t['feedback'] ?? 'Feedback',
                  subtitle: 'Report a bug or suggest a feature',
                  onTap: () => _go(UserFeedbackScreen()),
                ),
                _Row(
                  icon: 'img/share-svgrepo-com (1).svg', // ← replace
                  title: t['share'] ?? 'Share Pesums',
                  subtitle: 'Know someone who deserves real privacy?',
                  onTap: () {
                    Share.share(
                      'Your data isn\'t the product here.\n\n'
                      'Pesums is a private Android browser. It blocks ads, trackers and data '
                      'collection before they load, so nobody profiles you while you browse.\n\n'
                      'No analytics. No tracking. No data sold.\n\n'
                      'Try it free for 15 days:\n'
                      'https://play.google.com/store/apps/details?id=com.pesums.browser\n\n'
                      'https://pesums.com',
                      subject:
                          'Pesums: a browser that actually respects your privacy',
                    );
                  },
                ),
              ]),
              _sectionHeader(t['support'] ?? 'Support'),
              AnimatedBuilder(
                animation: Listenable.merge([
                  SupportService.instance.canShowButton,
                  SupportService.instance.isSupporter,
                ]),
                builder: (context, _) {
                  final canShow = SupportService.instance.canShowButton.value;
                  final supporter = SupportService.instance.isSupporter.value;
                  return _group([
                    if (canShow && supporter)
                      const _Row(
                        icon: 'img/filled-heart-svgrepo-com.svg', // ← replace
                        title: 'Thank you for supporting Pesums',
                        showArrow: false,
                        iconColor: Color(0xFFFF1408),
                      ),
                    if (canShow && !supporter)
                      _Row(
                        icon: 'img/love-svgrepo-com.svg', // ← replace
                        title:
                            'Support Pesums (${SupportService.instance.priceText})',
                        onTap: SupportService.instance.buy,
                      ),
                    _Row(
                      icon: 'img/end-quotes-svgrepo-com.svg', // ← replace
                      title: t['Readme'] ?? 'Read me',
                      subtitle: 'Internet and performance tips',
                      onTap: () => _go(NetworkHintWrapper()),
                    ),
                  ]);
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}








