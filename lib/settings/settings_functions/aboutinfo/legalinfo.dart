// ignore_for_file: deprecated_member_use, prefer_const_constructors, non_constant_identifier_names

import 'dart:ui';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pesums/AppLangChangFung/applangchangfund.dart';
import 'package:pesums/settings/settings_functions/aboutinfo/pesumsopensourcelicance.dart';
import 'package:pesums/settings/settings_functions/aboutinfo/pesumsprivacypolicy.dart';
import 'package:pesums/settings/settings_functions/aboutinfo/pesumstermsofservice.dart';
import 'package:pesums/settings/settings_functions/aboutinfo/softwarelicenseagreement.dart';

class LegaliNFO extends StatefulWidget {
  const LegaliNFO({super.key});
  @override
  State<LegaliNFO> createState() => _LegaliNFOState();
}

class _LegaliNFOState extends State<LegaliNFO> {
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

  @override
  Widget build(BuildContext context) {
    final t = languageManager.translations;

    final items = [
      (
        label: t['opensourcelicance'] ?? 'Open-source licenses',
        sub: 'Third-party libraries used in Pesums',
        page: const PesumsOpenSourceLINFOView(),
      ),
      (
        label: t['PesumsTermsofService'] ?? 'Terms of Service',
        sub: 'Usage rules and conditions',
        page: const PesumsTermsofService(),
      ),
      (
        label: t['PesumsPrivacyPolicy'] ?? 'Privacy Policy',
        sub: 'How Pesums handles your data',
        page: const PesumsPrivacyPolicyView(),
      ),
      (
        label: t['pesumslicance'] ?? 'Pesums License',
        sub: 'Software license agreement',
        page: const PesumsLicenseAgreementView(),
      ),
    ];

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
          t['lginfo'] ?? 'Legal information',
          style: const TextStyle(
            color: Color(0xFF222222),
            fontFamily: 'OCRF',
            fontSize: 20,
            letterSpacing: -0.5,
          ),
        ),
      ),
      body: ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(top: 8, bottom: 40),
        itemCount: items.length,
        separatorBuilder: (_, __) => const Divider(
          height: 1,
          thickness: 0.18,
          color: Color(0xFFEEEEEE),
          indent: 18,
          endIndent: 18,
        ),
        itemBuilder: (context, i) {
          final item = items[i];
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: item.page != null ? () => _go(item.page!) : null,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 16, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: 'OCRF',
                            letterSpacing: -0.2,
                            color: item.page != null
                                ? const Color(0xFF111111)
                                : const Color(0xFFBBBBBB),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.sub,
                          style: const TextStyle(
                            fontSize: 12,
                            fontFamily: 'OCRF',
                            color: Color(0xFF999999),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SvgPicture.asset(
                    'img/right-arrow-svgrepo-com.svg',
                    color: item.page != null
                        ? const Color(0xFFCCCCCC)
                        : const Color(0xFFE8E8E8),
                    height: 13,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Wrapper ───────────────────────────────────────────────────────────────────

class LegalInfo extends StatelessWidget {
  const LegalInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        toolbarHeight: 1,
        backgroundColor: const Color(0xFFFFFFFF),
        surfaceTintColor: Colors.white,
        elevation: 0,
      ),
      body: const LegaliNFO(),
    );
  }
}
