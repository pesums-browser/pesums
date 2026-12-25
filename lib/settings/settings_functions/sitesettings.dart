// ignore_for_file: deprecated_member_use, prefer_const_constructors, non_constant_identifier_names, use_build_context_synchronously

import 'package:pesums/pesums_color.dart';
import 'dart:ui';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter/material.dart';
import 'package:pesums/AppLangChangFung/applangchangfund.dart';
import 'package:pesums/achilles/achilles.dart';
import 'package:pesums/main_browser_pesums/logics/logicscodesdb.dart';
import 'package:sqflite/sqflite.dart';

// ── Switch theme ──────────────────────────────────────────────────────────────

Widget _pSwitch({required bool value, required ValueChanged<bool> onChanged}) {
  return Switch(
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
}

// ── Section header ────────────────────────────────────────────────────────────

Widget _sectionHeader(String label) => Padding(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 6),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontFamily: 'BBQ',
          color: Color.fromARGB(255, 138, 138, 138).pt,
          letterSpacing: -1,
        ),
      ),
    );

// ── Setting row (boolean switch) ────────────────────────────────────────────────

Widget _settingRow({
  required String title,
  required String subtitle,
  required bool value,
  required ValueChanged<bool> onChanged,
  bool danger = false,
}) {
  return GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => onChanged(!value),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 11, 12, 11),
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
                    color: danger
                        ? const Color(0xFFCC3300)
                        : const Color(0xFF111111).pt,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'OCRF',
                    color: value
                        ? const Color.fromARGB(255, 90, 90, 90).pt
                        : const Color.fromARGB(255, 111, 111, 111).pt,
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
}

// ── Setting row (multi-option picker) ───────────────────────────────────────────
//
// For fields with more than two states (adsAndTrackersSelectingValueGlobalDefault,
// cookiesSelectingValueGlobalDefault). Tapping opens a bottom sheet of radio
// options. This never touches per-host state — it's for GLOBAL defaults only.

class _SelectOption {
  final int value;
  final String label;
  const _SelectOption(this.value, this.label);
}

Widget _settingRowSelect({
  required BuildContext context,
  required String title,
  required String currentLabel,
  required List<_SelectOption> options,
  required int currentValue,
  required ValueChanged<int> onSelected,
}) {
  return GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => _showSelectSheet(
      context: context,
      title: title,
      options: options,
      currentValue: currentValue,
      onSelected: onSelected,
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 11, 12, 11),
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
                    color: Color(0xFF111111).pt,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  currentLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'OCRF',
                    color: Color.fromARGB(255, 90, 90, 90).pt,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.keyboard_arrow_down, color: Color(0xFF999999).pt),
        ],
      ),
    ),
  );
}

void _showSelectSheet({
  required BuildContext context,
  required String title,
  required List<_SelectOption> options,
  required int currentValue,
  required ValueChanged<int> onSelected,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white.pt,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'OCRF',
                    fontSize: 16,
                    color: Color(0xFF111111).pt,
                  ),
                ),
              ),
            ),
            ...options.map((opt) => RadioListTile<int>(
                  value: opt.value,
                  groupValue: currentValue,
                  activeColor: const Color(0xFFFF6123),
                  title: Text(
                    opt.label,
                    style: TextStyle(
                      fontFamily: 'OCRF',
                      fontSize: 15,
                      color: Color(0xFF111111).pt,
                    ),
                  ),
                  onChanged: (v) {
                    if (v != null) onSelected(v);
                    Navigator.of(sheetContext).pop();
                  },
                )),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
}

Widget _divider() => Divider(
      height: 1,
      thickness: 0.18,
      color: Color(0xFFEEEEEE).pt,
      indent: 18,
      endIndent: 18,
    );

// ── Page ──────────────────────────────────────────────────────────────────────

class SiteSettingsPage extends StatefulWidget {
  SiteSettingsPage({super.key});
  @override
  State<SiteSettingsPage> createState() => SiteSettingsPageState();
}

class SiteSettingsPageState extends State<SiteSettingsPage> {
  LanguageManager get languageManager => Get.find<LanguageManager>();
  final Achilles achilles = Get.find();

  SitesSettings sitesettings = Get.find();
  ShieldSettings shieldSettings = Get.find();

  @override
  void initState() {
    super.initState();
    sitesettings.loadSitesSettings();
    languageManager.loadLanguage();
  }

  String host = '';

  void getcsu() async {
    final currentUrl =
        (await shieldSettings.webViewController!.getUrl())?.toString();
    final hostname = Uri.tryParse(currentUrl.toString())?.host ?? currentUrl;
    host = hostname.toString();
  }

  void _toggle(VoidCallback body) {
    setState(body);
    setState(() {});
  }

  void _toggleAsyncnR(Future<void> Function() body) async {
    await body();
    setState(() {});
  }

  void _toggleAsync(Future<void> Function() body) async {
    await body();
    setState(() {});

    if (shieldSettings.webViewController != null) {
      await achilles.applyUserScripts(shieldSettings.webViewController!);
      shieldSettings.webViewController!.reload();
    }
  }

  // ── Labels for the two multi-option globals ──────────────────────────────────
  //
  // adsAndTrackersSelectingValueGlobalDefault: 1 = Aggressive, 2 = Standard, 3 = Off
  // cookiesSelectingValueGlobalDefault:        1 = Block all,  2 = Block third-party, 3 = Allow all
  //
  // These match the ordering used in _hostDefaults / host_shield (per-site),
  // so global and per-site stay on the same numbering.

  static const List<_SelectOption> _trackerOptions = [
    _SelectOption(1, 'Aggressive'),
    _SelectOption(2, 'Standard'),
    _SelectOption(3, 'Off — allow all trackers & ads'),
  ];

  static const List<_SelectOption> _cookieOptions = [
    _SelectOption(1, 'Block all cookies'),
    _SelectOption(2, 'Block third-party cookies'),
    _SelectOption(3, 'Allow all cookies'),
  ];

  String _trackerLabel(int? v) {
    switch (v) {
      case 1:
        return 'Aggressive — blocks the most trackers & ads (may break some sites). Applies to new & unvisited sites only. Does not affect the current site — change current site settings in Shield settings';
      case 2:
        return 'Standard — blocks known trackers & ads, safest for compatibility. Applies to new & unvisited sites only. Does not affect the current site — change current site settings in Shield settings';
      case 3:
        return 'Off — trackers & ads are not blocked. Applies to new & unvisited sites only. Does not affect the current site — change current site settings in Shield settings';
      default:
        return 'Standard';
    }
  }

  String _cookieLabel(int? v) {
    switch (v) {
      case 1:
        return 'Blocked entirely — sites cannot set any cookies (more sites may break). Applies to new & unvisited sites only. Does not affect the current site — change current site settings in Shield settings';
      case 2:
        return 'Cross-site tracking cookies blocked, first-party cookies allowed. Applies to new & unvisited sites only. Does not affect the current site — change current site settings in Shield settings';
      case 3:
        return 'All cookies allowed, including cross-site tracking cookies. Applies to new & unvisited sites only. Does not affect the current site — change current site settings in Shield settings';
      default:
        return 'Block third-party cookies';
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = sitesettings;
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
          t['Sitset'] ?? 'Global Site Settings',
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
            Padding(
              padding: const EdgeInsets.fromLTRB(11, 3, 11, 3),
              child: Text(
                '\nThese are your global default settings. New sites and sites you haven’t visit yet will use them.\n'
                'If you already changed a site settings in its (Shield Settings) that site keeps its own settings and ignores these.',
                style: TextStyle(
                  fontFamily: 'BBQ',
                  color: Color.fromARGB(255, 97, 97, 97).pt,
                  fontSize: 12,
                  wordSpacing: 6,
                  letterSpacing: -1,
                ),
              ),
            ),

            // ── PERMISSIONS ───────────────────────────────────────────────────
            // camera / microphone / ge0Locati0n are PURELY GLOBAL fields in
            // Achilles (no per-site variant, by design) — unchanged, read/write
            // the bare field names exactly as before.
            _sectionHeader('Permissions'),

            _settingRow(
              title: t['camera'] ?? 'Camera',
              subtitle: (achilles.cameraPermission ?? false)
                  ? 'Sites can request camera — applies to all sites'
                  : 'Blocked — no site can access camera (applies to all sites)',
              value: achilles.cameraPermission ?? false,
              onChanged: (v) => _toggleAsync(() async {
                await achilles.updatecameraPermission(v);
              }),
              danger: !(achilles.cameraPermission ?? false),
            ),
            _divider(),
            _settingRow(
              title: t['microphone'] ?? 'Microphone',
              subtitle: (achilles.microphonePermission ?? false)
                  ? 'Sites can request microphone — applies to all sites'
                  : 'Blocked — no site can access microphone (applies to all sites)',
              value: achilles.microphonePermission ?? false,
              onChanged: (v) => _toggleAsync(() async {
                await achilles.updatemicrophonePermission(v);
              }),
              danger: !(achilles.microphonePermission ?? false),
            ),
            _divider(),
            _settingRow(
              title: t['location'] ?? 'Location',
              subtitle: (achilles.ge0Locati0n ?? false)
                  ? 'Sites can request location — applies to all sites'
                  : 'Blocked — no site can access location (applies to all sites)',
              value: achilles.ge0Locati0n ?? false,
              onChanged: (v) => _toggleAsync(() async {
                await achilles.updatege0Locati0n(v);
              }),
            ),

            // ── PRIVACY ───────────────────────────────────────────────────────
            _sectionHeader('Privacy'),

            // Fingerprinting is one of the six split fields — reads/writes the
            // *GlobalDefault field now. updateblockFingerprinting() already
            // sets blockFingerprintingGlobalDefault internally, so no manual
            // field assignment needed here (and none should be added — writing
            // the bare `achilles.blockFingerprinting` here would silently
            // stomp whatever site is currently active, the exact bug this was
            // built to fix).
            _settingRow(
              title: t['Fingerprinting'] ?? 'Fingerprinting',
              subtitle: (achilles.blockFingerprintingGlobalDefault ?? false)
                  ? 'Canvas, WebGL, audio, font, hardware & sensors spoofed — only applies to new & unvisited sites'
                  : 'Sites can fingerprint your device — only applies to new & unvisited sites',
              value: achilles.blockFingerprintingGlobalDefault ?? false,
              onChanged: (v) => _toggleAsyncnR(() async {
                await achilles.updateblockFingerprinting(v);
              }),
              danger: !(achilles.blockFingerprintingGlobalDefault ?? false),
            ),
            _divider(),

            // webRTC is purely global (no per-site variant) — unchanged.
            _settingRow(
              title: 'WebRTC',
              subtitle: (achilles.webRTC ?? false)
                  ? 'IP protected — applies to all sites including current 1 too'
                  : 'Real IP may leak to sites — applies to all sites',
              value: achilles.webRTC ?? false,
              onChanged: (v) => _toggleAsync(() async {
                await s.updateWebRTC(v);
                achilles.webRTC = v;
              }),
              danger: !(achilles.webRTC ?? false),
            ),
            _divider(),

            // Block trackers & ads — global default. Reads/writes
            // adsAndTrackersSelectingValueGlobalDefault, NOT the bare
            // adsAndTrackersSelectingValue (that's the per-site field the
            // Shield popup owns). updateadsAndTrackersSelectingValue()
            // already sets the GlobalDefault field internally.
            _settingRowSelect(
              context: context,
              title: t['trackersAds'] ?? 'Block trackers & ads',
              currentLabel: _trackerLabel(
                  achilles.adsAndTrackersSelectingValueGlobalDefault),
              options: _trackerOptions,
              currentValue:
                  achilles.adsAndTrackersSelectingValueGlobalDefault ?? 2,
              onSelected: (v) => _toggleAsyncnR(() async {
                await achilles.updateadsAndTrackersSelectingValue(v);
              }),
            ),
            _divider(),

            // Block cookies — global default. Reads/writes
            // cookiesSelectingValueGlobalDefault, NOT the bare
            // cookiesSelectingValue (per-site, Shield popup's field).
            _settingRowSelect(
              context: context,
              title: t['blockCookies'] ?? 'Block cookies',
              currentLabel:
                  _cookieLabel(achilles.cookiesSelectingValueGlobalDefault),
              options: _cookieOptions,
              currentValue: achilles.cookiesSelectingValueGlobalDefault ?? 2,
              onSelected: (v) => _toggleAsyncnR(() async {
                await achilles.updatecookiesSelectingValue(v);
              }),
            ),

            // ── CONTENT ───────────────────────────────────────────────────────
            _sectionHeader('Content'),

            // blockScript is one of the six split fields — global default here.
            _settingRow(
              title: t['javascript'] ?? 'JavaScript',
              subtitle: (achilles.blockScriptGlobalDefault ?? false)
                  ? 'Blocked — some sites may break (applies to all sites)'
                  : 'Enabled (applies to all sites)',
              value: !(achilles.blockScriptGlobalDefault ?? false),
              onChanged: (v) => _toggleAsync(() async {
                await achilles.updateblockScript(!v);
              }),
              danger: achilles.blockScriptGlobalDefault ?? false,
            ),
            _divider(),

            // sitesStorage is purely global (no per-site variant) — unchanged.
            _settingRow(
              title: t['sitedatabase'] ?? 'Site storage',
              subtitle: (achilles.sitesStorage ?? true)
                  ? 'localStorage, IndexedDB, WebSQL allowed'
                  : 'Blocked — sites cannot store data on device',
              value: achilles.sitesStorage ?? true,
              onChanged: (v) => _toggleAsync(() async {
                await achilles.updatesitesStorage(v);
              }),
              danger: !(achilles.sitesStorage ?? true),
            ),
          ]),
    );
  }
}

// ── Wrapper ───────────────────────────────────────────────────────────────────

class SitSet extends StatelessWidget {
  SitSet({super.key});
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
      body: SiteSettingsPage(),
    );
  }
}

// ── Controller ────────────────────────────────────────────────────────────────

class SitesSettings extends GetxController {
  LanguageManager get languageManager => Get.find<LanguageManager>();
  ShieldSettings shieldSettings = Get.find();
  final Achilles achilles = Get.find();

  bool ads = false;
  bool camera = false;
  bool cookies = false;
  bool javascript = true;
  bool localdatabase = false;
  bool microphone = false;
  bool popups = false;
  bool speaker = false;
  bool canvas = false;
  bool webgl = false;
  bool audiofp = false;

  static final SitesSettings _instance = SitesSettings._internal();
  factory SitesSettings() => _instance;
  SitesSettings._internal();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await openDatabase(
      'mpspss.db',
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE bvssettings (
            id INTEGER PRIMARY KEY,
            location INTEGER,
            camera INTEGER,
            microphone INTEGER,
            cookies INTEGER,
            javascript INTEGER,
            popups INTEGER,
            localdatabase INTEGER,
            speaker INTEGER,
            ads INTEGER,
            webrtc INTEGER,
            canvas INTEGER,
            webgl INTEGER,
            audiofp INTEGER
          );
        ''');
        await db.insert('bvssettings', {
          'id': 1,
          'location': 0,
          'camera': 0,
          'microphone': 0,
          'cookies': 0,
          'javascript': 1,
          'popups': 0,
          'localdatabase': 0,
          'ads': 0,
          'speaker': 0,
          'webrtc': 1,
          'canvas': 0,
          'webgl': 0,
          'audiofp': 0,
        });
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // safely add new columns if upgrading from version 1
        final cols = ['webrtc', 'canvas', 'webgl', 'audiofp'];
        for (final col in cols) {
          try {
            await db.execute(
                'ALTER TABLE bvssettings ADD COLUMN $col INTEGER DEFAULT 0');
          } catch (_) {}
        }
      },
    );
    return _database!;
  }

  Future<Map<String, Object?>> getAllSettings() async {
    final db = await database;
    final result = await db.query('bvssettings', where: 'id = 1');
    return result.isNotEmpty ? result.first : {};
  }

  Future<void> loadSitesSettings() async {
    final s = await getAllSettings();
    camera = s['camera'] == 1;
    microphone = s['microphone'] == 1;
    cookies = s['cookies'] == 1;
    javascript = s['javascript'] == 1;
    popups = s['popups'] == 1;
    localdatabase = s['localdatabase'] == 1;
    ads = s['ads'] == 1;
    speaker = s['speaker'] == 1;
    canvas = s['canvas'] == 1;
    webgl = s['webgl'] == 1;
    audiofp = s['audiofp'] == 1;
    achilles.webRTC = s['webrtc'] == 1;
  }

  Future<void> _update(String key, bool value) async {
    final db = await database;
    await db.update('bvssettings', {key: value ? 1 : 0}, where: 'id = 1');
  }

  Future<void> updateLocation(bool v) => _update('location', v);
  Future<void> updateCamera(bool v) => _update('camera', v);
  Future<void> updateMicrophone(bool v) => _update('microphone', v);
  Future<void> updateCookies(bool v) => _update('cookies', v);
  Future<void> updateJavaScript(bool v) => _update('javascript', v);
  Future<void> updatePopups(bool v) => _update('popups', v);
  Future<void> updateLocalDatabase(bool v) => _update('localdatabase', v);
  Future<void> updateAds(bool v) => _update('ads', v);
  Future<void> updateSpeaker(bool v) => _update('speaker', v);
  Future<void> updateWebRTC(bool v) => _update('webrtc', v);
  Future<void> updateCanvas(bool v) => _update('canvas', v);
  Future<void> updateWebGL(bool v) => _update('webgl', v);
  Future<void> updateAudioFP(bool v) => _update('audiofp', v);
}
