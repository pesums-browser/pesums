// ignore_for_file: deprecated_member_use, prefer_const_constructors, non_constant_identifier_names, await_only_futures

import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';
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

Widget _sectionHeader(String label) => Padding(
      padding: const EdgeInsets.fromLTRB(18, 24, 18, 6),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontFamily: 'OCRF',
          color: Color.fromARGB(255, 98, 98, 98),
          letterSpacing: 0.8,
        ),
      ),
    );

Widget _divider() => const Divider(
      height: 1,
      thickness: 0.18,
      color: Color(0xFFEEEEEE),
      indent: 18,
      endIndent: 18,
    );

Widget _navRow({
  required String title,
  String? subtitle,
  required VoidCallback onTap,
  bool destructive = false,
}) =>
    GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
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
                      fontSize: 17,
                      fontFamily: 'OCRF',
                      letterSpacing: -0.2,
                      color: destructive
                          ? const Color(0xFFCC3300)
                          : const Color(0xFF111111),
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        fontFamily: 'OCRF',
                        color: Color.fromARGB(255, 109, 109, 109),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SvgPicture.asset(
              'img/right-arrow-svgrepo-com.svg',
              color: const Color(0xFFCCCCCC),
              height: 13,
            ),
          ],
        ),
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

// ===== PLAY STORE UPDATE (Google's own UI) =====
  static bool _playUpdateChecked = false;
  StreamSubscription<InstallStatus>? _updateSub;

  Future<void> checkPlayUpdate() async {
    if (_playUpdateChecked) return;
    _playUpdateChecked = true;
    try {
      final info = await InAppUpdate.checkForUpdate();

      // Update already downloaded earlier, but the app was never restarted
      if (info.installStatus == InstallStatus.downloaded) {
        _showUpdateReadySnackbar();
        return;
      }

      if (info.updateAvailability != UpdateAvailability.updateAvailable) return;
      if (!info.flexibleUpdateAllowed) return;

      // Listen BEFORE starting, so the "downloaded" event cannot be missed
      _updateSub?.cancel();
      _updateSub = InAppUpdate.installUpdateListener.listen((status) {
        if (status == InstallStatus.downloaded) {
          _updateSub?.cancel();
          _updateSub = null;
          _showUpdateReadySnackbar();
        } else if (status == InstallStatus.failed ||
            status == InstallStatus.canceled) {
          _updateSub?.cancel();
          _updateSub = null;
        }
      });

      // This line makes Google Play show ITS OWN "Update available" sheet
      final result = await InAppUpdate.startFlexibleUpdate();
      if (result != AppUpdateResult.success) {
        _updateSub?.cancel();
        _updateSub = null;
      }
    } catch (e) {
      print(
          'checkPlayUpdate: $e'); // expected on debug builds (not owned by Play)
      _updateSub?.cancel();
      _updateSub = null;
    }
  }

// The only custom UI: the bar from the middle screenshot
  void _showUpdateReadySnackbar() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Update downloaded'),
        duration: const Duration(days: 1), // stays until the user taps Restart
        action: SnackBarAction(
          label: 'Restart',
          onPressed: () async {
            try {
              await InAppUpdate
                  .completeFlexibleUpdate(); // Google's "Installing..." screen
            } catch (e) {
              print('completeFlexibleUpdate: $e');
            }
          },
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    languageManager.loadLanguage();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await checkPlayUpdate();
    });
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
      backgroundColor: const Color(0xFFFFFFFF),
      body: GestureDetector(
        onHorizontalDragUpdate: (d) {
          if (d.delta.dx > 0)              Navigator.of(context).pop();
        },
        child: SafeArea(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 12),
            children: [
              // ── GENERAL ─────────────────────────────────────────────────
              _sectionHeader(t['general'] ?? 'General'),

              _navRow(
                title: t['downloads activity'] ?? 'Downloads',
                subtitle: 'Downloaded files path',
                onTap: () => _go(Jctc2()),
              ),
              _divider(),
             
              _navRow(
                title: t['wireless & network'] ?? 'Wireless & Network',
                subtitle: 'System network settings',
                onTap: () =>
                    AppSettings.openAppSettings(type: AppSettingsType.wireless),
              ),
              // ── PRIVACY & SECURITY ───────────────────────────────────────
              _sectionHeader(t['network & privacy'] ?? 'Privacy & Security'),

              _navRow(
                title: t['sitesetting'] ?? 'Site Settings',
                subtitle:
                    'Camera, Cookies, Location, JS, WebRTC, Fingerprinting, Ad-tracekrs',
                onTap: () => _go(SitSet()),
              ),
              _divider(),
              _navRow(
                title: t['searchingprivaycontrol'] ?? 'Privacy Controls',
                subtitle: 'History, tabs, bookmarks, search',
                onTap: () => _go(SexrxPrivacyControlls()),
              ),
             

              // ── SECURITY ─────────────────────────────────────────────────
              _sectionHeader(t['securityandsearch'] ?? 'Security'),

              _navRow(
                title: t['passger'] ?? 'Passwords Manager',
                subtitle: 'Stored credentials',
                onTap: () => _go(PasswordManagerScreen()),
              ),

              // ── ABOUT & SUPPORT ──────────────────────────────────────────
              _sectionHeader(t['info'] ?? 'About'),

              _navRow(
                title: t['aboutpesums'] ?? 'About Pesums',
                subtitle: 'Version, licenses, open source',
                onTap: () => _go(Jctc5()),
              ),
              _divider(),
              _navRow(
                title: t['feedback'] ?? 'Feedback',
                subtitle: 'Report a bug or suggest a feature',
                onTap: (){
Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => UserFeedbackScreen(),
          transitionDuration: Duration.zero,
        ),
      );
                }
              ),
              _divider(),
              _navRow(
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
              _divider(),

              _sectionHeader(t['support'] ?? 'Support'),

              ValueListenableBuilder<bool>(
                valueListenable: SupportService.instance.canShowButton,
                builder: (context, canShow, _) {
                  if (!canShow) return const SizedBox.shrink();
                  return ValueListenableBuilder<bool>(
                    valueListenable: SupportService.instance.isSupporter,
                    builder: (context, supporter, _) {
                      if (supporter) {
                        return const ListTile(
                          leading: Icon(
                            Icons.favorite,
                            color: Color(0xFFFF1408),
                          ),
                          title: Text(
                            'Thank you for supporting Pesums',
                            style: TextStyle(
                              fontSize: 17,
                              fontFamily: 'OCRF',
                              letterSpacing: -0.2,
                              color: Color.fromARGB(255, 10, 10, 10),
                            ),
                          ),
                        );
                      }
                      return ListTile(
                        leading: const Icon(Icons.favorite_border),
                        title: Text(
                          'Support Pesums (${SupportService.instance.priceText})',
                          style: TextStyle(
                            fontSize: 17,
                            fontFamily: 'OCRF',
                            letterSpacing: -0.2,
                            color: Color.fromARGB(255, 10, 10, 10),
                          ),
                        ),
                        onTap: SupportService.instance.buy,
                      );
                    },
                  );
                },
              ),
              _divider(),
              _navRow(
                title: t['Readme'] ?? 'Read me',
                subtitle: 'Internet and performance tips',
                onTap: () => _go(NetworkHintWrapper()),
              ),
              // _divider(),
              // _navRow(
              //   title: t['SHIELD.MKV'] ??
              //       'SHIELD.MKV',
              //   subtitle: "Every page loads through Shield, behind the scenes.",
              //   onTap: () {
              //     Navigator.push(
              //       context,
              //       PageRouteBuilder(
              //         pageBuilder: (_, __, ___) => ShieldAnimationScreen(),
              //         transitionDuration: Duration.zero,
              //       ),
              //     );
              //   },
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
