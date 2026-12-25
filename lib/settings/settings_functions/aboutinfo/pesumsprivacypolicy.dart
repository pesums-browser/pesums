// ignore_for_file: deprecated_member_use, prefer_const_constructors, non_constant_identifier_names

import 'package:pesums/pesums_color.dart';
import 'dart:ui';
import 'package:flutter_email_sender/flutter_email_sender.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pesums/AppLangChangFung/applangchangfund.dart';

// ── Text styles ───────────────────────────────────────────────────────────────

TextStyle get _h1 => TextStyle(
  fontSize: 21,
  fontFamily: 'OCRF',
  fontWeight: FontWeight.bold,
  color: Color(0xFF111111).pt,
  height: 1.3,
  letterSpacing: -0.5,
);

TextStyle get _h2 => TextStyle(
  fontSize: 16,
  fontFamily: 'OCRF',
  fontWeight: FontWeight.bold,
  color: Color(0xFF111111).pt,
  height: 1.4,
  letterSpacing: -0.3,
);

TextStyle get _body => TextStyle(
  fontSize: 15,
  fontFamily: 'OCRF',
  color: Color(0xFF333333).pt,
  height: 1.6,
);

TextStyle get _meta => TextStyle(
  fontSize: 12,
  fontFamily: 'OCRF',
  color: Color(0xFF999999).pt,
  height: 1.4,
);

// ── Builders ──────────────────────────────────────────────────────────────────

Widget _section(String title, String body) => Padding(
      padding: const EdgeInsets.fromLTRB(0, 24, 0, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: _h2),
          const SizedBox(height: 8),
          Text(body, style: _body),
        ],
      ),
    );

Widget _divider() => Padding(
      padding: EdgeInsets.only(top: 24),
      child: Divider(height: 1, thickness: 0.18, color: Color(0xFFEEEEEE).pt),
    );

// ── Page ──────────────────────────────────────────────────────────────────────

class PesumsPrivacyPolicy extends StatefulWidget {
  const PesumsPrivacyPolicy({super.key});
  @override
  State<PesumsPrivacyPolicy> createState() => _PesumsPrivacyPolicyState();
}

class _PesumsPrivacyPolicyState extends State<PesumsPrivacyPolicy> {
  LanguageManager get languageManager => Get.find<LanguageManager>();

  @override
  void initState() {
    super.initState();
    languageManager.loadLanguage();
  }

  Future<void> _sendEmail() async {
    await FlutterEmailSender.send(Email(
      body: '',
      subject: 'Privacy Policy Inquiry',
      recipients: ['contact@pesums.com'],
      isHTML: false,
    ));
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
          icon: SvgPicture.asset('img/3.svg', height: 22, color: Colors.black.pt),
        ),
        title: Text(
          t['PesumsPrivacyPolicy'] ?? 'Privacy Policy',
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
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 60),
        children: [
          // ── Header ──────────────────────────────────────────────────────
          Text('Pesums Browser\nPrivacy Policy', style: _h1),
          const SizedBox(height: 6),
          Text('Last updated: November 19, 2026', style: _meta),

          _divider(),

          // ── Core promise ─────────────────────────────────────────────────
          _section(
            'Our Core Promise',
            'Pesums collects no personal data. Not your browsing history. Not your searches. Not your passwords. Not your device information. Nothing.\n\nThis is not a marketing claim — it is a technical reality. Pesums is built so that your data never leaves your device. There are no Pesums servers receiving your information, because none of that information is ever sent.\n\nWe cannot misuse, sell, or leak data we never receive. Your privacy is protected by architecture, not by policy.',
          ),

          _divider(),

          // ── Zero data ────────────────────────────────────────────────────
          _section(
            'Zero Data Collection',
            'Pesums does not collect, store, transmit, or have any access to the following:\n\n· Your browsing history\n· Your passwords and login data\n· Your search queries\n· Your downloads\n· Your location or IP address\n· Your device information or fingerprint\n· Your email address or any account information\n· Your personal information of any kind\n\nThere is no exception list. There is no asterisk. The above is complete for everything you do inside the browser.\n\nPesums has no accounts, no sign-up, no trial, no license keys, and no device identifiers. We do not know who you are, how many devices you use, or whether you use Pesums at all.',
          ),

          _divider(),

          // ── How it works ─────────────────────────────────────────────────
          _section(
            'How Pesums Works Without Your Data',
            'Everything Pesums does, it does locally on your device. Block lists, cookie rules, password storage, browsing history if you choose to keep one, and all settings are stored on your device only.\n\nPesums does not communicate with Pesums-owned servers to function. There is no round-trip to the cloud. The browser is built offline-first. Your data is yours and goes nowhere.',
          ),

          _divider(),

          // ── Shield ───────────────────────────────────────────────────────
          _section(
            'Pesums Shield',
            'Pesums Shield is our built-in protection layer. All rules are stored locally and enforced locally — offline-first, no cloud dependency.\n\n· Ad Blocker — blocks banner, pop-up, video, and native ads; also prevents malvertising\n· Tracker Blocker — stops Google Analytics, Facebook Pixel, and thousands of other tracking services\n· Cookie Protection — blocks third-party tracking cookies; first-party cookies permitted under your rules\n· Anti-Fingerprinting — prevents canvas, WebGL, audio, and font fingerprinting\n· HTTPS Enforcement — upgrades connections to secure HTTPS wherever possible\n· Script Protection — blocks malicious injected scripts\n· Cryptojacking Prevention — stops secret cryptocurrency mining on your device\n\nYour browsing destinations are never transmitted to any server — not even for security purposes.',
          ),

          _divider(),

          // ── No tracking ──────────────────────────────────────────────────
          _section(
            'No Tracking. No Profiling. No Following.',
            'Pesums blocks every known method used to follow you across the web:\n\n· No cookie tracking\n· No pixel tracking\n· No browser fingerprinting\n· No canvas fingerprinting\n· No WebGL fingerprinting\n· No audio fingerprinting\n· No font fingerprinting\n· No cross-site tracking\n· No behavioral profiling',
          ),

          _divider(),

          // ── Control ──────────────────────────────────────────────────────
          _section(
            'You Are in Complete Control',
            'Whatever is stored locally on your device is fully under your control:\n\n· Clear browsing data anytime\n· Private browsing mode — no local record saved\n· Auto-delete on close\n· Cookie rules per site, enforced locally',
          ),

          _divider(),

          // ── Free & supported ─────────────────────────────────────────────
          _section(
            'Free for Everyone, Supported by People Like You',
            'Pesums is free. Every feature is available to every user, with no trial, no subscription, and no account.\n\nPesums is built and maintained by one independent developer. It has no ads, no investors, and no data to sell — so the only way it can keep going is if people who value it choose to help. That is the whole business model: a free browser, kept alive by voluntary support.\n\nHow support works:\n\n· Support is optional. You can use Pesums forever without paying anything.\n· Supporting does not unlock any feature and does not change how the browser works. It only shows a small thank-you heart in the app.\n· You can support more than once if you want to.\n· The payment is made through Google Play, under Google\'s own terms and privacy policy. Pesums never sees your card details, your name, or your email, and we keep no record of who supported.\n· To show the thank-you heart, Pesums saves one value on your device only: the time you supported. It is never sent anywhere.\n· Refunds follow Google Play\'s refund policy.\n\nWhat this means for your privacy: because support comes from users and not from advertisers or data buyers, Pesums has no reason to collect anything about you. If fewer people support Pesums, development may slow down — but it will never turn to selling or collecting your data.',
          ),

          _divider(),

          // ── Third-party components ───────────────────────────────────────
          _section(
            'Third-Party Components',
            'Pesums is not built entirely from scratch — like virtually all software, it relies on some open-source components and one outside service to function. Being honest about this is part of being honest with you.\n\nFor browsing, this means only local, on-device, open-source components — nothing that phones home, because your browsing never leaves your device in the first place.\n\nThe one outside service involved is Google Play. If you install or update Pesums through Google Play, or choose to support Pesums, Google handles that installation, update, or payment under its own privacy policy. Pesums does not receive any personal information from this.\n\nWe do not add tracking SDKs, analytics services, or ad networks. We do not sell data to anyone, for any reason.',
          ),

          _divider(),

          // ── Older versions ───────────────────────────────────────────────
          _section(
            'Older Versions of Pesums',
            'Earlier versions of Pesums included a trial and license system that stored an email address, a license key, and a device identifier on our server. That system has been completely removed from this version, and this version does not send anything to it.\n\nOnce older versions are no longer in use, the remaining data from that system will be deleted. Payment records from earlier purchases remain with the payment processor under its own privacy policy.',
          ),

          _divider(),

          // ── Children ─────────────────────────────────────────────────────
          _section(
            'Children\'s Privacy',
            'Because Pesums collects no personal information from anyone, there are no special rules or exceptions for children. We treat all users identically: we collect nothing from any of them.',
          ),

          _divider(),

          // ── Open source ──────────────────────────────────────────────────
          _section(
            'Open Source & Transparent',
            'Pesums is built on open-source technology. The code is publicly available for inspection. Security researchers, privacy advocates, and developers can verify that Pesums does exactly what it says. No backdoors. No hidden trackers. No secret data collection.',
          ),

          _divider(),

          // ── Changes ──────────────────────────────────────────────────────
          _section(
            'Changes to This Privacy Policy',
            'If this policy ever needs to change, the updated version will be posted here with a revised date. Our commitment to collecting zero user data is permanent — that will not change.',
          ),

          _divider(),

          // ── Contact ──────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Questions About Privacy?', style: _h2),
                const SizedBox(height: 8),
                Text(
                  'For any questions about our privacy practices or to report a concern, contact us:',
                  style: _body,
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: _sendEmail,
                  child: Text(
                    'contact@pesums.com',
                    style: TextStyle(
                      fontSize: 15,
                      fontFamily: 'OCRF',
                      color: Color(0xFF111111).pt,
                      decoration: TextDecoration.underline,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Wrapper ───────────────────────────────────────────────────────────────────

class PesumsPrivacyPolicyView extends StatelessWidget {
  const PesumsPrivacyPolicyView({super.key});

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
      body: const PesumsPrivacyPolicy(),
    );
  }
}