// ignore_for_file: deprecated_member_use, prefer_const_constructors, non_constant_identifier_names

import 'dart:ui';
import 'package:flutter_email_sender/flutter_email_sender.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pesums/AppLangChangFung/applangchangfund.dart';

// ── Text styles ───────────────────────────────────────────────────────────────

const _h1 = TextStyle(
  fontSize: 21,
  fontFamily: 'OCRF',
  fontWeight: FontWeight.bold,
  color: Color(0xFF111111),
  height: 1.3,
  letterSpacing: -0.5,
);

const _h2 = TextStyle(
  fontSize: 16,
  fontFamily: 'OCRF',
  fontWeight: FontWeight.bold,
  color: Color(0xFF111111),
  height: 1.4,
  letterSpacing: -0.3,
);

const _body = TextStyle(
  fontSize: 15,
  fontFamily: 'OCRF',
  color: Color(0xFF333333),
  height: 1.6,
);

const _meta = TextStyle(
  fontSize: 12,
  fontFamily: 'OCRF',
  color: Color(0xFF999999),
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

Widget _divider() => const Padding(
      padding: EdgeInsets.only(top: 24),
      child: Divider(height: 1, thickness: 0.18, color: Color(0xFFEEEEEE)),
    );

// ── Page ──────────────────────────────────────────────────────────────────────

class PesumsLicenseAgreement extends StatefulWidget {
  const PesumsLicenseAgreement({super.key});
  @override
  State<PesumsLicenseAgreement> createState() => _PesumsLicenseAgreementState();
}

class _PesumsLicenseAgreementState extends State<PesumsLicenseAgreement> {
  LanguageManager get languageManager => Get.find<LanguageManager>();

  @override
  void initState() {
    super.initState();
    languageManager.loadLanguage();
  }

  Future<void> _sendEmail() async {
    await FlutterEmailSender.send(Email(
      body: '',
      subject: 'License Agreement Inquiry',
      recipients: ['contact@pesums.com'],
      isHTML: false,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final t = languageManager.translations;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(0, 255, 255, 255),
        foregroundColor: const Color.fromARGB(0, 255, 255, 255),
        surfaceTintColor: const Color.fromARGB(0, 255, 255, 255),
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 46, sigmaY: 64),
            child: Container(color: Colors.transparent),
          ),
        ),
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: SvgPicture.asset('img/3.svg', height: 22, color: Colors.black),
        ),
        title: Text(
          t['PesumsLicenseAgreement'] ?? 'License Agreement',
          style: const TextStyle(
            color: Color(0xFF222222),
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
          Text('Pesums Browser\nSoftware License Agreement', style: _h1),
          const SizedBox(height: 6),
          const Text('Last updated: September 8, 2026', style: _meta),

          _divider(),

          // ── Acceptance ───────────────────────────────────────────────────
          _section(
            'Acceptance of Terms',
            'This is a legal agreement between you and Pesums governing your use of the Pesums Browser application ("Pesums", "the App"). By downloading, installing, activating a license, or starting a trial, you agree to be bound by this Agreement. If you do not agree, do not install or use the App.',
          ),

          _divider(),

          // ── Grant of license ─────────────────────────────────────────────
          _section(
            'Grant of License',
            'Subject to your compliance with this Agreement, Pesums grants you a limited, non-exclusive, non-transferable, revocable license to install and use the App on up to three (3) devices at a time, tied to the license key issued to you at purchase.\n\nThis is a license to use the software, not a sale. All rights not expressly granted to you are reserved.',
          ),

          _divider(),

          // ── Trial ────────────────────────────────────────────────────────
          _section(
            'Free Trial',
            'New devices are eligible for a one-time, fifteen (15) day free trial. Trial eligibility is tied to your device and, once used, cannot be reset or extended by reinstalling the App or clearing local app data. Starting a trial requires a working network connection at the time you request it.\n\nAt the end of the trial period, continued use of certain features requires an active license.',
          ),

          _divider(),

          // ── Device limits ────────────────────────────────────────────────
          _section(
            'Device Limits and Activation',
            'Each license key may be active on up to three (3) devices at the same time. Activating a fourth device requires first logging out ("deactivating") an existing device from your account, which frees that slot for reuse.\n\nLogging out a device does not delete your license or its history — it pauses that device\'s slot so it can be reactivated later, or so another device can take its place.',
          ),

          _divider(),

          // ── Restrictions ─────────────────────────────────────────────────
          _section(
            'Restrictions',
            'You agree not to:\n\n· Reverse engineer, decompile, or disassemble the App, except to the extent such restriction is prohibited by law\n· Circumvent, disable, or interfere with license verification, activation limits, or trial eligibility checks\n· Share, resell, sublicense, or transfer your license key to another person\n· Use automated tools, scripts, or bots to interact with license or trial endpoints\n· Use the App for any unlawful purpose',
          ),

          _divider(),

          // ── Data collected for licensing ─────────────────────────────────
          _section(
            'Data Collected for Licensing',
            'Pesums\' browsing features are built to collect no personal data — see our Privacy Policy for that commitment. Operating a license system, however, requires us to store a limited, separate set of information strictly to verify and manage your license:\n\n· The email address and license key associated with your purchase\n· A device identifier for each device you activate or trial, generated locally by your device and not derived from personally identifying hardware information\n· A human-readable device label (e.g. manufacturer and model) and Android version, for your own reference when managing devices on your account\n· Timestamps of activation, trial start, and last-seen activity\n· The IP address and outcome of license and trial verification attempts, retained temporarily for fraud and abuse prevention\n\nThis information is used only to operate the licensing system — enforcing device limits, trial eligibility, and verifying purchases — and is never used to track your browsing activity, which never leaves your device.',
          ),

          _divider(),

          // ── Payment ──────────────────────────────────────────────────────
          _section(
            'Payment and Refunds',
            'Payments are processed by Lemon Squeezy, acting as merchant of record, under their own terms and privacy policy. Pesums does not receive or store your payment card details.\n\nRefund eligibility is determined by the refund policy in effect at the time of your purchase, as stated at checkout. Pesums reserves the right to decline refunds where there is evidence of abuse of the trial or license system.',
          ),

          _divider(),

          // ── Termination ──────────────────────────────────────────────────
          _section(
            'Termination',
            'Pesums may suspend or terminate your license if you violate this Agreement, including attempts to circumvent activation limits, fraud, or chargebacks. Upon termination, your right to use the App ends immediately. Locally stored browsing data on your device — history, passwords, cookies, settings — is yours and is not affected by license termination; it remains on your device unless you delete it yourself.',
          ),

          _divider(),

          // ── Warranty disclaimer ──────────────────────────────────────────
          _section(
            'Disclaimer of Warranties',
            'The App is provided "as is" and "as available," without warranty of any kind, express or implied, including but not limited to warranties of merchantability, fitness for a particular purpose, and non-infringement. Pesums does not warrant that the App will be uninterrupted, error-free, or available at all times.',
          ),

          _divider(),

          // ── Limitation of liability ──────────────────────────────────────
          _section(
            'Limitation of Liability',
            'To the maximum extent permitted by law, Pesums\' total liability to you for any claim arising from this Agreement or your use of the App is limited to the amount you paid for your license in the twelve (12) months preceding the claim. Pesums is not liable for any indirect, incidental, special, or consequential damages.',
          ),

          _divider(),

          // ── Changes ──────────────────────────────────────────────────────
          _section(
            'Changes to This Agreement',
            'This Agreement may be updated from time to time. The updated version will be posted here with a revised date. Continued use of the App after changes take effect constitutes acceptance of the updated Agreement.',
          ),

          _divider(),

          // ── Governing law ─────────────────────────────────────────────────
          _section(
            'Governing Law',
            'This Agreement is governed by the laws of the jurisdiction in which Pesums operates, without regard to conflict of law principles. Any dispute arising from this Agreement will be resolved in accordance with those laws.',
          ),

          _divider(),

          // ── Contact ──────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Questions About This Agreement?', style: _h2),
                const SizedBox(height: 8),
                const Text(
                  'For any questions about your license or this agreement, contact us:',
                  style: _body,
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: _sendEmail,
                  child: const Text(
                    'contact@pesums.com',
                    style: TextStyle(
                      fontSize: 15,
                      fontFamily: 'OCRF',
                      color: Color(0xFF111111),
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

class PesumsLicenseAgreementView extends StatelessWidget {
  const PesumsLicenseAgreementView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        toolbarHeight: 1,
        backgroundColor: const Color(0xFFFFFFFF),
        surfaceTintColor: Colors.white,
        elevation: 0,
      ),
      body: const PesumsLicenseAgreement(),
    );
  }
}