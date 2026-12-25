// ignore_for_file: deprecated_member_use, prefer_const_constructors, non_constant_identifier_names

import 'package:pesums/pesums_color.dart';
import 'dart:ui';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pesums/AppLangChangFung/applangchangfund.dart';

// ── Styles ────────────────────────────────────────────────────────────────────

TextStyle get _body => TextStyle(
      fontSize: 14,
      fontFamily: 'OCRF',
      color: Color(0xFF888888).pt,
      height: 1.6,
    );

TextStyle get _strong => TextStyle(
      fontSize: 14,
      fontFamily: 'OCRF',
      color: Color(0xFF111111).pt,
      fontWeight: FontWeight.w600,
      height: 1.6,
    );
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

Widget _title(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(18, 13, 18, 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 16,
          fontFamily: 'OCRF',
          letterSpacing: -0.2,
          color: Color(0xFF111111).pt,
        ),
      ),
    );

Widget _rich(List<InlineSpan> spans) => Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 13),
      child: Text.rich(TextSpan(style: _body, children: spans)),
    );

TextSpan _b(String s) => TextSpan(text: s, style: _strong);
TextSpan _t(String s) => TextSpan(text: s);

Widget _point(String lead, String rest) => Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 9, right: 10),
            child: Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: Color(0xFFBBBBBB).pt,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Expanded(
            child: Text.rich(
              TextSpan(style: _body, children: [_b(lead), _t(rest)]),
            ),
          ),
        ],
      ),
    );

// ── Page ──────────────────────────────────────────────────────────────────────

class NetworkHint extends StatefulWidget {
  const NetworkHint({super.key});
  @override
  State<NetworkHint> createState() => _NetworkHintState();
}

class _NetworkHintState extends State<NetworkHint> {
  LanguageManager get languageManager => Get.find<LanguageManager>();

  @override
  void initState() {
    super.initState();
    languageManager.loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    final t = languageManager.translations;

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
          icon:
              SvgPicture.asset('img/3.svg', height: 22, color: Colors.black.pt),
        ),
        title: Text(
          t['internethint'] ?? 'Internet & Performance',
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
          // ── OVERVIEW ─────────────────────────────────────────────────────
          _sectionHeader('Overview'),
          _title('Your connection decides your speed'),
          _rich([
            _t('Pesums is built to be fast, but every page still has to '
                'download first. '),
            _b('The quality of your internet is the biggest factor '),
            _t('in how the browser feels.'),
          ]),

          // ── GOOD ─────────────────────────────────────────────────────────
          _sectionHeader('Good internet'),
          _title('Stable and fast connection'),
          _rich([
            _t('If you have '),
            _b('good, stable internet'),
            _t(', Pesums works great:'),
          ]),
          _point('Pages load fast. ', 'Little to no waiting.'),
          _point('Smooth browsing. ', 'No hanging or freezing mid-load.'),
          _point(
              'Reliable downloads ', 'and fewer failed or half-loaded pages.'),
          const SizedBox(height: 5),
          _divider(),

          // ── BAD ──────────────────────────────────────────────────────────
          _sectionHeader('Bad internet'),
          _title('Weak or unstable connection'),
          _rich([
            _t('If your connection is weak or keeps dropping, '),
            _b('you need a better one. '),
            _t('There is nothing the browser can do to load pages faster '
                'than your network delivers them.'),
          ]),
          _point('Slow loading ', 'or pages that never finish.'),
          _point('Stalls and timeouts ', 'while a page is loading.'),
          _point('Failed downloads ', 'and broken or partial pages.'),
          const SizedBox(height: 5),
          _divider(),

          // ── TIP ──────────────────────────────────────────────────────────
          _sectionHeader('Quick fix'),
          _title('Before you blame the browser'),
          _rich([
            _t('Try switching between '),
            _b('Wi-Fi'),
            _t(' and '),
            _b('mobile data'),
            _t(', move closer to your router, or test another app. If '
                'everything is slow, the problem is your connection.'),
          ]),
        ],
      ),
    );
  }
}

// ── Wrapper ───────────────────────────────────────────────────────────────────

class NetworkHintWrapper extends StatelessWidget {
  const NetworkHintWrapper({super.key});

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
      body: const NetworkHint(),
    );
  }
}
