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

class PesumsTermsofServicefc extends StatefulWidget {
  const PesumsTermsofServicefc({super.key});
  @override
  State<PesumsTermsofServicefc> createState() => _PesumsTermsofServicefcState();
}

class _PesumsTermsofServicefcState extends State<PesumsTermsofServicefc> {
  LanguageManager get languageManager => Get.find<LanguageManager>();

  @override
  void initState() {
    super.initState();
    languageManager.loadLanguage();
  }

  Future<void> _sendEmail() async {
    await FlutterEmailSender.send(Email(
      body: '',
      subject: 'Terms of Service Inquiry',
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
          t['PesumsTermsofService'] ?? 'Terms of Service',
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
          Text('Pesums Browser\nTerms of Service', style: _h1),
          const SizedBox(height: 6),
          Text('Last updated: February 8, 2026', style: _meta),

          _divider(),

          // ── What Pesums is ───────────────────────────────────────────────
          _section(
            'What Pesums Is',
            'Pesums is an independent, privacy-focused Android browser developed by a solo developer. It is not a corporation. It is not a funded company. It is independent software built by one person with the goal of giving users a browser that does not surveil them.\n\nThese terms are written to be honest and readable, not to protect a legal department.',
          ),

          _divider(),

          // ── Acceptance ───────────────────────────────────────────────────
          _section(
            'Acceptance of Terms',
            'By downloading, installing, or using Pesums in any manner, you acknowledge that you have read and agree to be bound by these Terms and our Privacy Policy. If you do not agree to these Terms, do not use Pesums.',
          ),

          _divider(),

          // ── Eligibility ──────────────────────────────────────────────────
          _section(
            'Eligibility',
            'Pesums is available to users of all ages. If you are under 18, you should have your parent or guardian\'s permission to use it. Because Pesums collects no personal data, there are no special restrictions based on age.',
          ),

          _divider(),

          // ── License ──────────────────────────────────────────────────────
          _section(
            'License to Use Pesums',
            'Pesums grants you a personal, non-exclusive, non-transferable license to download, install, and use Pesums Browser on your Android device for personal use.\n\nWhat you can do:\n· Install Pesums on devices you own\n· Use Pesums for personal and professional browsing\n· Share and recommend Pesums freely\n· Inspect open-source components under their respective licenses\n\nWhat you cannot do:\n· Repackage or redistribute Pesums under a different name or brand\n· Remove or alter Pesums branding, logos, or copyright notices\n· Use Pesums for any illegal or unauthorized purpose\n· Use Pesums to distribute malware, viruses, or other harmful code\n· Reverse-engineer proprietary portions of Pesums beyond what open-source licenses explicitly permit',
          ),

          _divider(),

          // ── Open source ──────────────────────────────────────────────────
          _section(
            'Open Source Components',
            'Pesums is built using open-source libraries and components governed by their respective licenses including MIT, Apache 2.0, and others as documented in the app. Nothing in these Terms limits rights you already have under those open-source licenses.',
          ),

          _divider(),
          // ── Free & support ───────────────────────────────────────────────
          _section(
            'Free to Use & Optional Support',
            'Pesums is free to use. There is no trial, no subscription, and no license key.\n\nYou may choose to support the project through an optional in-app contribution made through Google Play. Supporting is voluntary, does not unlock any feature, and does not give you any special rights. Payments are handled by Google Play, and refund requests follow Google Play\'s refund policy.',
          ),

          _divider(),
          // ── Updates ──────────────────────────────────────────────────────
          _section(
            'Updates',
            'Pesums does not automatically install updates on your device. When updates are available, they are distributed through the app store or direct download. You choose whether to install them. We recommend keeping Pesums updated to benefit from the latest security and stability improvements.',
          ),

          _divider(),

          // ── Responsibilities ─────────────────────────────────────────────
          _section(
            'Your Responsibilities',
            'Pesums gives you significant freedom as a browser. That freedom comes with the expectation that you use it legally and responsibly. You agree not to use Pesums to:\n\n· Violate any local, national, or international law\n· Infringe on the intellectual property rights of others\n· Harass, threaten, or harm others\n· Distribute malware, viruses, or other malicious software\n· Engage in fraud, identity theft, or deceptive practices\n· Attempt to gain unauthorized access to computer systems or networks\n· Distribute spam or unsolicited communications\n· Impersonate any person or entity',
          ),

          _divider(),

          // ── IP ───────────────────────────────────────────────────────────
          _section(
            'Intellectual Property',
            'The Pesums name, logo, and visual identity are the property of the Pesums project. You may not use them to represent a different product or create the impression of affiliation with or endorsement by Pesums without explicit written permission.\n\nReferring to Pesums accurately in a review, comparison, or article does not require permission.',
          ),

          _divider(),

          // ── Disclaimers ──────────────────────────────────────────────────
          _section(
            'Disclaimers',
            'Pesums is provided as-is. We build it carefully and take its quality seriously, but we cannot guarantee it will always be error-free or that it will protect against every possible online threat. The internet carries real risks that no browser eliminates completely. You use Pesums knowing this.\n\nPesums is a tool for accessing websites. We are not responsible for the content of websites you visit through the browser, nor do we endorse any website or service you reach using Pesums.',
          ),

          _divider(),

          // ── Liability ────────────────────────────────────────────────────
                 _section(
            'Limitation of Liability',
            'To the extent permitted by applicable law, Pesums and its developer are not liable for any indirect, incidental, special, consequential, or punitive damages arising from your use of the browser — including any loss of data or device issues. Pesums is free to use, and our total liability in any circumstance is limited to the amount you voluntarily contributed through in-app support, if any.',
          ),
          _divider(),

          // ── Termination ──────────────────────────────────────────────────
          _section(
            'Termination',
            'You may stop using Pesums at any time by uninstalling it. Because Pesums stores everything locally on your device, uninstalling it removes your local data. There is no account to close and no server-side record of you to delete — there is nothing on our side that represents you.',
          ),

          _divider(),

          // ── Changes ──────────────────────────────────────────────────────
          _section(
            'Changes to These Terms',
            'If these terms change, the updated version will be posted here with a revised date. Continuing to use Pesums after changes are posted means you accept the revised terms. If you disagree, stop using Pesums.',
          ),

          _divider(),

          // ── Disputes ─────────────────────────────────────────────────────
          _section(
            'Disputes',
            'If you have any dispute or concern related to Pesums, contact us first. We are reachable, we are independent, and we respond personally. Our goal is always to resolve issues fairly and directly.',
          ),

          _divider(),

          // ── Contact ──────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Contact', style: _h2),
                const SizedBox(height: 8),
                Text(
                  'For any questions about these Terms of Service:',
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

class PesumsTermsofService extends StatelessWidget {
  const PesumsTermsofService({super.key});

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
      body: const PesumsTermsofServicefc(),
    );
  }
}